function Get-SCCMCIComplianceSummary {
    <#
    .SYNOPSIS
        Aggregates SCCM CI compliance state across a set of machines.

    .DESCRIPTION
        For each provided ResourceID, pulls
        SMS_G_System_CI_ComplianceState rows and tallies them per
        CI: how many machines evaluated the CI, how many found it
        applicable, and how many came back Compliant /
        NonCompliant / Unknown.

        Pass -CIID to restrict the aggregation to a known set of CIs
        (the typical "I only care about the CIs my in-scope
        baselines reference" use case). Without -CIID every CI seen
        across the requested machines is summarised - useful for an
        unfiltered fleet view, more expensive in memory.

    .PARAMETER SCCMAPI
        SCCM connection. Defaults to $Global:SCCMAPI.

    .PARAMETER ResourceID
        One or more machine ResourceIDs to evaluate.

    .PARAMETER CIID
        Optional filter: only aggregate rows whose CI_ID is in this
        list.

    .OUTPUTS
        [PSCustomObject[]] with one row per distinct CI. All
        compliance fields are at the *machine* granularity (worst
        state across the (CI, Machine, User) rows of that machine
        wins) so the counts add up to MachineCount and compare
        cleanly to the in-scope total:
            CIID         : the CI being summarised
            Name         : LocalizedDisplayName (from the first row
                           that mentioned this CI)
            MachineCount : distinct ResourceIDs that reported any
                           row for this CI. The gap "in-scope -
                           MachineCount" is the set of machines
                           that did not submit anything (abandoned,
                           freshly onboarded, evaluation cycle
                           pending, ...).
            Compliant    : machines whose worst row state is
                           Compliant (every row Compliant).
            NonCompliant : machines whose worst row state is
                           NonCompliant (at least one row failing).
            Unknown      : machines with rows but no Compliant nor
                           NonCompliant (e.g. not-applicable rows
                           only).
            Evaluations  : raw SCCM row count (CI x Machine x User
                           tuples). Useful to spot per-user CIs:
                           Evaluations > MachineCount means at
                           least one machine ran the CI under
                           several user contexts.
            CompliantResIDs    : [int[]] ResourceIDs of compliant
                                 machines (worst-state = Compliant).
            NonCompliantResIDs : [int[]] ResourceIDs of non-compliant
                                 machines.
            UnknownResIDs      : [int[]] ResourceIDs of machines
                                 with rows but no Compliant /
                                 NonCompliant.

    .EXAMPLE
        $machineIds = Get-SCCMCollectionMember -CollectionID 'STG00012' |
            Where-Object ResourceType -eq 5 |
            Select-Object -ExpandProperty ResourceID

        Get-SCCMCIComplianceSummary -ResourceID $machineIds |
            Where-Object NonCompliant -gt 0 |
            Sort-Object NonCompliant -Descending

    .NOTES
        Author  : Loic Ade
        Version : 1.2.0

        1.2.0 (2026-06-05, Loic Ade) - Replace the per-ResourceID
                             loop with a single batched call to the
                             new Get-SCCMCIComplianceState
                             (int[] -ResourceID + int[] -CIID with
                             chunked OR'd OData filters). When -CIID
                             is passed, the filter is applied
                             server-side so the response shrinks to
                             only the relevant CI rows. Also push
                             a 4-column -Select down to AdminService
                             (CI_ID, ResourceID, ComplianceState,
                             LocalizedDisplayName) which drops the
                             wire payload by ~70% vs. the default
                             12-column row. ~500 round-trips collapse
                             to ~17 batched calls; the aggregation
                             pass stays unchanged.

        1.1.0 (2026-06-02, Loic Ade) - Switch the Compliant /
                             NonCompliant / Unknown buckets to
                             *machine-level worst-state* aggregation:
                             a machine is NonCompliant if any of its
                             (CI, User) rows is NonCompliant, Unknown
                             if rows exist but none are Compliant nor
                             NonCompliant, Compliant otherwise. The
                             three buckets now sum to MachineCount,
                             which is the distinct ResourceID count
                             (already added earlier) - so a per-user
                             CI no longer produces "more compliant
                             rows than machines". The raw row count
                             is kept as Evaluations for visibility
                             into per-user CIs (Evaluations >
                             MachineCount = at least one machine had
                             several user contexts). The old
                             row-level Applicable column is dropped:
                             machines with only IsApplicable=0 rows
                             land in Unknown by the worst-state rule.

        1.0.0 (2026-06-01, Loic Ade) - Initial version.
    #>
    [CmdletBinding()]
    Param(
        [AllowNull()]
        [object]$SCCMAPI,

        [Parameter(Mandatory, Position = 0)]
        [int[]]$ResourceID,

        [int[]]$CIID
    )
    Process {
        $hAgg = @{}

        # Single batched pull: Get-SCCMCIComplianceState chunks the
        # ResourceID list into OR'd OData filters and combines them
        # with the (optional) CIID filter server-side, so the
        # response carries only the rows that matter to the
        # aggregation - no client-side relevance filter needed.
        # -Select restricts the AdminService response to the four
        # columns this aggregation actually reads; SMS_G_System_CI_
        # ComplianceState rows ship with 12+ columns by default,
        # dropping the rest cuts the wire payload by ~70%.
        $aRows = @()
        try {
            $hArgs = @{
                SCCMAPI    = $SCCMAPI
                ResourceID = $ResourceID
                Select     = @('CI_ID','ResourceID','ComplianceState','LocalizedDisplayName')
            }
            if ($CIID) { $hArgs['CIID'] = $CIID }
            $aRows = @(Get-SCCMCIComplianceState @hArgs)
        } catch {
            Write-Warning "Get-SCCMCIComplianceSummary : Get-SCCMCIComplianceState batch failed - $($_.Exception.Message)"
            return @()
        }

        foreach ($oC in $aRows) {
            $iCi = [int]$oC.CI_ID
            if (-not $hAgg.ContainsKey($iCi)) {
                $hAgg[$iCi] = [PSCustomObject][ordered]@{
                    CIID               = $iCi
                    Name               = $oC.LocalizedDisplayName
                    MachineCount       = 0
                    Compliant          = 0
                    NonCompliant       = 0
                    Unknown            = 0
                    Evaluations        = 0
                    CompliantResIDs    = @()
                    NonCompliantResIDs = @()
                    UnknownResIDs      = @()
                    # ResourceID -> worst-state rank seen so far.
                    # Rank ladder (worst wins): NonCompliant > Unknown
                    # > Compliant. Materialised into machine-level
                    # counts in the second pass below; stripped from
                    # the returned object.
                    _MachineState      = @{}
                }
            }
            $hAgg[$iCi].Evaluations++
            $iResId = [int]$oC.ResourceID
            if ($iResId -le 0) { continue }
            $iRank = switch ([int]$oC.ComplianceState) {
                1       { 1 }   # Compliant
                2       { 3 }   # NonCompliant
                default { 2 }   # Unknown / not-applicable / ...
            }
            $oM = $hAgg[$iCi]._MachineState
            if (-not $oM.ContainsKey($iResId) -or $oM[$iResId] -lt $iRank) {
                $oM[$iResId] = $iRank
            }
        }
        # Second pass: tally per-machine worst-state into the
        # machine-level Compliant / NonCompliant / Unknown counts
        # and the matching ResourceID lists. MachineCount = distinct
        # ResourceIDs that ever reported.
        foreach ($oR in $hAgg.Values) {
            $oR.MachineCount = $oR._MachineState.Count
            $aC = New-Object 'System.Collections.Generic.List[int]'
            $aN = New-Object 'System.Collections.Generic.List[int]'
            $aU = New-Object 'System.Collections.Generic.List[int]'
            foreach ($iK in $oR._MachineState.Keys) {
                switch ($oR._MachineState[$iK]) {
                    1 { $oR.Compliant++; $aC.Add($iK) }
                    2 { $oR.Unknown++; $aU.Add($iK) }
                    3 { $oR.NonCompliant++; $aN.Add($iK) }
                }
            }
            $oR.CompliantResIDs    = $aC.ToArray()
            $oR.NonCompliantResIDs = $aN.ToArray()
            $oR.UnknownResIDs      = $aU.ToArray()
            $oR.PSObject.Properties.Remove('_MachineState')
        }
        return @($hAgg.Values)
    }
}
