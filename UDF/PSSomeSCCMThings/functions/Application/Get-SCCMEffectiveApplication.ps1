function Get-SCCMEffectiveApplication {
    <#
    .SYNOPSIS
        Aggregates every SCCM Application deployed on a set of
        collections, with the application's display metadata.

    .DESCRIPTION
        For each input CollectionID, queries
        SMS_ApplicationAssignment and unions the AssignedCIs (each
        AssignedCI is an application's CI_ID). Each application is
        then resolved via Get-SCCMApplication (which tries
        SMS_ApplicationLatest first and falls back to SMS_Application
        for the rare case where the Latest projection is empty for
        the requested CI_ID).

        The Targets list of each row keeps the CollectionIDs that
        actually deployed the application within the input scope.

    .PARAMETER SCCMAPI
        SCCM connection. Defaults to $Global:SCCMAPI.

    .PARAMETER CollectionID
        One or more CollectionIDs to walk.

    .OUTPUTS
        [PSCustomObject[]] with one row per distinct application CI:
            CIID         : the application's CI_ID
            App          : SMS_ApplicationLatest (or fallback
                           SMS_Application) row, or $null if the
                           metadata fetch failed
            Targets      : [string[]] CollectionIDs that deployed it

    .EXAMPLE
        Get-SCCMEffectiveApplication -CollectionID @($scopeCols) |
            Sort-Object { $_.App.LocalizedDisplayName }

    .NOTES
        Author  : Loic Ade
        Version : 1.1.0

        1.1.0 (2026-06-05, Loic Ade) - Two batched passes instead
                             of two per-element loops. The
                             assignment pull is a single
                             Get-SCCMApplicationAssignment call
                             against the whole CollectionID set
                             (chunked internally); the metadata
                             pull is a single Get-SCCMApplication
                             call against the whole CIID set. ~2
                             round-trip groups instead of
                             N(collections) + N(apps).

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
        # the client side. Each SMS_ApplicationAssignment row
        # carries a TargetCollectionID (which scope it deploys on)
        # and an AssignedCIs[] (which application CI_IDs deploy
        # there).
        try {
            $aAssignments = @(Get-SCCMApplicationAssignment -SCCMAPI $SCCMAPI -CollectionID $CollectionID)
            foreach ($oA in $aAssignments) {
                $sTarget = $oA.TargetCollectionID
                foreach ($iCi in @($oA.AssignedCIs)) {
                    $iCi = [int]$iCi
                    if (-not $hByCi.Contains($iCi)) {
                        $hByCi[$iCi] = [PSCustomObject]@{
                            CIID    = $iCi
                            App     = $null
                            Targets = New-Object 'System.Collections.Generic.List[string]'
                        }
                    }
                    if ($sTarget -and $sTarget -notin $hByCi[$iCi].Targets) {
                        $hByCi[$iCi].Targets.Add($sTarget)
                    }
                }
            }
        } catch {
            Write-Warning "Get-SCCMEffectiveApplication : Get-SCCMApplicationAssignment batch - $($_.Exception.Message)"
        }

        # Pass 2: one batched metadata pull for every distinct
        # application CI_ID surfaced above. Get-SCCMApplication
        # transparently does the SMS_ApplicationLatest -> SMS_
        # Application fallback for CIs not in the Latest view.
        if ($hByCi.Count -gt 0) {
            try {
                $aCIIDs = @($hByCi.Keys | ForEach-Object { [int]$_ })
                $aApps  = @(Get-SCCMApplication -SCCMAPI $SCCMAPI -CIID $aCIIDs)
                foreach ($oApp in $aApps) {
                    if ($null -eq $oApp.CI_ID) { continue }
                    $iCi = [int]$oApp.CI_ID
                    if ($hByCi.Contains($iCi) -and -not $hByCi[$iCi].App) {
                        # First-write-wins: SMS_ApplicationLatest
                        # rows come back before SMS_Application
                        # fallbacks, so the Latest row sticks.
                        $hByCi[$iCi].App = $oApp
                    }
                }
            } catch {
                Write-Verbose "Get-SCCMEffectiveApplication : Get-SCCMApplication batch failed - $($_.Exception.Message)"
            }
        }
        return @($hByCi.Values)
    }
}
