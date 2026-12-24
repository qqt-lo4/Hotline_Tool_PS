function Get-SCCMEffectiveBaseline {
    <#
    .SYNOPSIS
        Aggregates every SCCM Configuration Baseline deployed on a
        set of collections, with the baseline's display metadata.

    .DESCRIPTION
        For each input CollectionID, queries SMS_BaselineAssignment
        and unions the AssignedCIs (each AssignedCI is a baseline's
        CI_ID). Each baseline is then resolved against
        SMS_ConfigurationBaselineInfo so the caller gets
        LocalizedDisplayName / LocalizedDescription / CIVersion in
        the same row.

        The Targets list of each row keeps the CollectionIDs that
        actually deployed the baseline within the input scope, so
        the caller can distinguish a baseline deployed on every
        scope collection from one deployed on a single sub-scope.

    .PARAMETER SCCMAPI
        SCCM connection. Defaults to $Global:SCCMAPI.

    .PARAMETER CollectionID
        One or more CollectionIDs to walk.

    .OUTPUTS
        [PSCustomObject[]] with one row per distinct baseline CI:
            CIID         : the baseline's CI_ID
            Baseline     : SMS_ConfigurationBaselineInfo row, or
                           $null if the metadata fetch failed
            Targets      : [string[]] CollectionIDs that deployed it

    .EXAMPLE
        # Baselines effective on every collection containing an
        # in-scope machine
        Get-SCCMEffectiveBaseline -CollectionID @($scopeCols)

    .NOTES
        Author  : Loic Ade
        Version : 1.1.0

        1.1.0 (2026-06-05, Loic Ade) - Two batched passes instead
                             of two per-element loops. The
                             assignment pull is a single
                             Get-SCCMBaselineAssignment call against
                             the whole CollectionID set (chunked
                             internally); the metadata pull is a
                             single Get-SCCMConfigurationBaseline
                             call against the whole CIID set. ~2
                             round-trip groups instead of
                             N(collections) + N(baselines).

        1.0.0 (2026-06-01, Loic Ade) - Initial version.
    #>
    [CmdletBinding()]
    Param(
        [AllowNull()]
        [object]$SCCMAPI,

        [Parameter(Mandatory, Position = 0)]
        [string[]]$CollectionID
    )
    Process {
        # Plain @{} (Hashtable), NOT [ordered]@{}. OrderedDictionary
        # treats an integer indexer as a POSITIONAL index, so
        # $od[16808341] tries to read the 16-millionth entry and
        # throws ArgumentOutOfRangeException(index). We key by
        # integer CI_IDs - Hashtable's indexer is always key-based.
        $hByCi = @{}
        if ($CollectionID.Count -eq 0) { return @() }

        # Pass 1: one batched assignment pull, then group by CI on
        # the client side. Each SMS_BaselineAssignment row carries
        # a TargetCollectionID (which scope it deploys on) and an
        # AssignedCIs[] (which baseline CI_IDs deploy there).
        try {
            $aAssignments = @(Get-SCCMBaselineAssignment -SCCMAPI $SCCMAPI -CollectionID $CollectionID)
            foreach ($oA in $aAssignments) {
                $sTarget = $oA.TargetCollectionID
                foreach ($iCi in @($oA.AssignedCIs)) {
                    $iCi = [int]$iCi
                    if (-not $hByCi.Contains($iCi)) {
                        $hByCi[$iCi] = [PSCustomObject]@{
                            CIID     = $iCi
                            Baseline = $null
                            Targets  = New-Object 'System.Collections.Generic.List[string]'
                        }
                    }
                    if ($sTarget -and $sTarget -notin $hByCi[$iCi].Targets) {
                        $hByCi[$iCi].Targets.Add($sTarget)
                    }
                }
            }
        } catch {
            Write-Warning "Get-SCCMEffectiveBaseline : Get-SCCMBaselineAssignment batch - $($_.Exception.Message)"
        }

        # Pass 2: one batched metadata pull for every distinct
        # baseline CI_ID surfaced above.
        if ($hByCi.Count -gt 0) {
            try {
                $aCIIDs = @($hByCi.Keys | ForEach-Object { [int]$_ })
                $aMeta  = @(Get-SCCMConfigurationBaseline -SCCMAPI $SCCMAPI -CIID $aCIIDs)
                foreach ($oB in $aMeta) {
                    $iCi = [int]$oB.CI_ID
                    if ($hByCi.Contains($iCi)) { $hByCi[$iCi].Baseline = $oB }
                }
            } catch {
                Write-Verbose "Get-SCCMEffectiveBaseline : Get-SCCMConfigurationBaseline batch failed - $($_.Exception.Message)"
            }
        }
        return @($hByCi.Values)
    }
}
