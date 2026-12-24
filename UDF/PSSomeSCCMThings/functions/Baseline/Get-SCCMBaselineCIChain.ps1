function Get-SCCMBaselineCIChain {
    <#
    .SYNOPSIS
        Returns the list of Configuration Items referenced by an
        SCCM Configuration Baseline, with each CI's display metadata.

    .DESCRIPTION
        Walks SMS_CIRelation for FromCIID = the baseline's CI_ID,
        then resolves each ToCIID against SMS_ConfigurationItem to
        return rich rows: the CI's friendly name, type code, version,
        IsUserDefined flag, plus the SMS_CIRelation RelationType so
        the caller can distinguish direct references from
        dependency / supplementary relations.

        A Configuration Baseline can itself reference other
        baselines (CIType_ID = 2). The helper RECURSES into those
        sub-baselines so the chain bottoms out on actual rule CIs
        (CIType_ID = 3 or 5). Each row carries a Depth and
        ParentBaselineCIID so the caller can reconstruct the tree.
        A $hSeen guard prevents infinite loops if SCCM authors ever
        end up with a cyclic baseline graph.

        With -LeafOnly the result drops the sub-baseline rows so
        callers that only care about rule CIs (the typical
        "extract DCM rules + remediation scripts" use case) get
        just the leaves.

        With -NoDetails the helper skips the per-CI metadata fetch
        and returns just the relation rows (faster when the caller
        only needs the CI ID list). -NoDetails also disables
        recursion since the CIType is required to know which rows
        to walk into.

    .PARAMETER SCCMAPI
        SCCM connection. Defaults to $Global:SCCMAPI.

    .PARAMETER BaselineCIID
        CI_ID of the Configuration Baseline to walk.

    .PARAMETER NoDetails
        Skip the per-CI SMS_ConfigurationItem fetch. Result rows
        carry CIID + RelationType only; Name / Type / CIVersion /
        IsAuthored are $null. Disables recursion.

    .PARAMETER LeafOnly
        Drop rows whose CIType_ID is 2 (sub-baseline). The result
        contains only rule CIs (typically CIType 3 or 5), which is
        what the DCM rule / remediation-script extraction needs.

    .OUTPUTS
        [PSCustomObject[]] with:
            BaselineCIID       : the top-level baseline this row was
                                 derived from
            ParentBaselineCIID : the CIID of the baseline (top or
                                 sub) that directly references this
                                 row; equal to BaselineCIID at depth 0
            CIID               : the referenced CI's CI_ID
            RelationType       : SMS_CIRelation.RelationType code
            Depth              : 0 for direct references of
                                 BaselineCIID, 1 for sub-baseline
                                 references, etc.
            Name               : CI LocalizedDisplayName (or $null with -NoDetails)
            Type               : CIType_ID (or $null with -NoDetails)
            CIVersion          : CI revision (or $null with -NoDetails)
            IsAuthored         : IsUserDefined flag (or $null with -NoDetails)

    .EXAMPLE
        Get-SCCMBaselineCIChain -BaselineCIID 16808341

    .EXAMPLE
        # Just the rule CIs of every in-scope baseline, no sub-baselines
        $baselines | ForEach-Object {
            Get-SCCMBaselineCIChain -BaselineCIID $_.CIID -LeafOnly
        } | Select-Object -ExpandProperty CIID -Unique

    .NOTES
        Author  : Loic Ade
        Version : 1.0.0

        1.0.0 (2026-06-01, Loic Ade) - Initial version. Walks
                             SMS_CIRelation from BaselineCIID and
                             resolves each ToCIID against
                             SMS_ConfigurationItem. Recurses on
                             sub-baselines (CIType_ID = 2) so the
                             chain bottoms out on actual rule CIs;
                             rows expose Depth and ParentBaselineCIID
                             for tree reconstruction. Cycle guard
                             via $hSeen. -LeafOnly drops sub-baseline
                             rows when only rule CIs matter.
                             -NoDetails skips the per-CI metadata
                             fetch (and disables recursion).
    #>
    [CmdletBinding()]
    Param(
        [AllowNull()]
        [object]$SCCMAPI,

        [Parameter(Mandatory, Position = 0)]
        [int]$BaselineCIID,

        [switch]$NoDetails,

        [switch]$LeafOnly
    )
    Process {
        $aResult = New-Object 'System.Collections.Generic.List[psobject]'
        # Cycle / dedup guard: same CI reached via multiple sub-baseline
        # paths shows up once. Key by CIID.
        $hSeen = @{}
        # Walk queue: each entry carries the parent baseline CIID
        # whose CIRelation we resolve, and the depth from the top.
        $aQueue = New-Object 'System.Collections.Generic.Queue[psobject]'
        $aQueue.Enqueue([PSCustomObject]@{ ParentCIID = $BaselineCIID; Depth = 0 })

        while ($aQueue.Count -gt 0) {
            $oCur  = $aQueue.Dequeue()
            $aRels = @(Get-SCCMCIRelation -SCCMAPI $SCCMAPI -FromCIID $oCur.ParentCIID)
            foreach ($oRel in $aRels) {
                $iCi = [int]$oRel.ToCIID
                if ($iCi -le 0) { continue }
                if ($hSeen.ContainsKey($iCi)) { continue }
                $hSeen[$iCi] = $true

                $oRow = [PSCustomObject][ordered]@{
                    BaselineCIID       = $BaselineCIID
                    ParentBaselineCIID = $oCur.ParentCIID
                    CIID               = $iCi
                    RelationType       = $oRel.RelationType
                    Depth              = $oCur.Depth
                    Name               = $null
                    Type               = $null
                    CIVersion          = $null
                    IsAuthored         = $null
                }
                if (-not $NoDetails) {
                    try {
                        $oCi = @(Get-SCCMConfigurationItem -SCCMAPI $SCCMAPI -CIID $iCi) | Select-Object -First 1
                        if ($oCi) {
                            $oRow.Name       = $oCi.LocalizedDisplayName
                            $oRow.Type       = $oCi.CIType_ID
                            $oRow.CIVersion  = $oCi.CIVersion
                            $oRow.IsAuthored = $oCi.IsUserDefined
                        }
                    } catch {
                        Write-Verbose "Get-SCCMBaselineCIChain : Get-SCCMConfigurationItem ($iCi) failed - $($_.Exception.Message)"
                    }
                    # CIType_ID = 2 is a Configuration Baseline. Authored
                    # baselines may wrap other baselines so we need to
                    # follow that edge to reach the rule CIs. Recursion
                    # is only safe when -NoDetails is off because we
                    # need CIType_ID to make the call.
                    if ([int]$oRow.Type -eq 2) {
                        $aQueue.Enqueue([PSCustomObject]@{ ParentCIID = $iCi; Depth = $oCur.Depth + 1 })
                    }
                }
                if ($LeafOnly -and [int]$oRow.Type -eq 2) { continue }
                $aResult.Add($oRow)
            }
        }
        return $aResult
    }
}
