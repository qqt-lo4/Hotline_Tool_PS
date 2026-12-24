function Get-SCCMInstalledSoftware {
    <#
    .SYNOPSIS
        Retrieves Add/Remove Programs entries observed by SCCM
        Hardware Inventory for a given resource.

    .DESCRIPTION
        Queries SMS_G_System_ADD_REMOVE_PROGRAMS (32-bit view) and
        SMS_G_System_ADD_REMOVE_PROGRAMS_64 (64-bit view) for the
        requested ResourceID and returns the union. The
        AdminService exposes the columns without the historical
        "_0" WMI suffix, so rows carry DisplayName, Publisher,
        Version, InstallDate, ProdID, RevisionID, TimeStamp,
        GroupID, ResourceID.

        The function does NOT deduplicate within a single machine
        (a product appearing in both ARP hives surfaces twice);
        downstream callers that aggregate across multiple machines
        for a fleet view should dedup themselves on
        (Publisher, DisplayName, Version).

    .PARAMETER SCCMAPI
        SCCM connection. Defaults to $Global:SCCMAPI.

    .PARAMETER ResourceID
        One or more exact SCCM ResourceIDs (numeric). Multi-value
        calls fan out into OR'd OData filters chunked at -BatchSize
        so a fleet inventory pull resolves in a handful of
        round-trips instead of one per device.

    .PARAMETER BatchSize
        Maximum ResourceID values per OData request. Default: 50.

    .OUTPUTS
        [PSCustomObject[]] - ARP rows from both 32-bit and 64-bit
        classes, concatenated. Each row carries its ResourceID so
        the caller can group by device. Empty array when no device
        has inventoried software.

    .EXAMPLE
        Get-SCCMInstalledSoftware -ResourceID 16777220 |
            Sort-Object DisplayName

    .EXAMPLE
        # Fleet pull, grouped by device
        $aRows = Get-SCCMInstalledSoftware -ResourceID @(16777220, 16777221, 16777222)
        $aRows | Group-Object ResourceID

    .NOTES
        Author  : Loic Ade
        Version : 1.1.0

        1.1.0 (2026-06-05, Loic Ade) - Accept int[] for -ResourceID
                             with chunked OR'd OData filters via
                             -BatchSize. The CMMC export's per-
                             machine installed-software loop
                             collapses to two batched calls (one
                             per ARP hive) instead of two per device.

        1.0.1 (2026-06-01, Loic Ade) - Doc fix: AdminService
                             exposes ARP columns without the
                             historical "_0" suffix. Behaviour
                             unchanged - this helper just hands
                             rows through verbatim - but consumers
                             that referenced DisplayName0 /
                             Publisher0 / Version0 should drop
                             the suffix.
        1.0.0 (2026-05-29, Loic Ade) - Initial version.
    #>
    [CmdletBinding()]
    Param(
        [AllowNull()]
        [object]$SCCMAPI,

        [Parameter(Mandatory)]
        [int[]]$ResourceID,

        [int]$BatchSize = 50
    )
    Process {
        if ($ResourceID.Count -eq 0) { return @() }
        $aResult = @()
        foreach ($sClass in @('SMS_G_System_ADD_REMOVE_PROGRAMS',
                              'SMS_G_System_ADD_REMOVE_PROGRAMS_64')) {
            for ($iOffset = 0; $iOffset -lt $ResourceID.Count; $iOffset += $BatchSize) {
                $iEnd    = [Math]::Min($iOffset + $BatchSize - 1, $ResourceID.Count - 1)
                $aBatch  = $ResourceID[$iOffset..$iEnd]
                $sFilter = "(" + (($aBatch | ForEach-Object { "ResourceID eq $_" }) -join " or ") + ")"
                try {
                    $aResult += Invoke-SCCMRestMethod -SCCMAPI $SCCMAPI -Class $sClass -Filter $sFilter
                } catch {
                    Write-Verbose "Get-SCCMInstalledSoftware : $sClass batch ($iOffset-$iEnd) failed - $($_.Exception.Message)"
                }
            }
        }
        return $aResult
    }
}
