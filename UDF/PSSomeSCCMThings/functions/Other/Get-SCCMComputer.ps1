function Get-SCCMComputer {
    <#
    .SYNOPSIS
        Retrieves a computer resource from SCCM.

    .DESCRIPTION
        Queries the SCCM AdminService API for SMS_R_System rows.
        Supports lookup by Name (wildcard via
        ConvertTo-SCCMODataFilter) or by ResourceID (exact match).

        Use -ResourceID when the caller has already discovered the
        ID via SMS_FullCollectionMembership or
        SMS_G_System_CI_ComplianceState: it's a single-row exact
        lookup whose result includes the discovery metadata
        (CreationDate, LastLogonTimestamp, AgentTime[]) the audit
        export needs to surface "last communication" /
        "first seen" columns.

    .PARAMETER SCCMAPI
        The SCCM API connection object (from Connect-SCCMAPI).
        Defaults to $Global:SCCMAPI.

    .PARAMETER Name
        Computer name. Wildcards allowed (translated via
        ConvertTo-SCCMODataFilter).

    .PARAMETER ResourceID
        Numeric ResourceID. Exact match.

    .OUTPUTS
        [PSCustomObject[]] - SMS_R_System rows.

    .EXAMPLE
        Get-SCCMComputer -Name "PC-001"

    .EXAMPLE
        Get-SCCMComputer -ResourceID 16793773

    .PARAMETER BatchSize
        Maximum number of ResourceID values per OData request when
        the caller passes an array. Default: 50. Keeps URL length
        safely under typical IIS / AdminService URL limits.

    .NOTES
        Author  : Loic Ade
        Version : 1.2.0

        1.2.0 (2026-06-05, Loic Ade) - Accept int[] for -ResourceID.
                             Multi-value calls fan out into OR'd
                             OData filters chunked at -BatchSize so
                             the CMMC export's per-machine
                             enrichment phase resolves in ~10 round-
                             trips instead of one per device.

        1.1.0 (2026-06-02, Loic Ade) - Add -ResourceID parameter
                             set. Exposed so the CMMC export can
                             enrich each in-scope machine with
                             CreationDate / LastLogonTimestamp /
                             AgentTime without re-querying by name
                             (482 name calls were slower and could
                             clash on duplicate hostnames).

        1.0.0 - Initial version.
    #>
    [CmdletBinding(DefaultParameterSetName = 'ByName')]
    Param(
        [AllowNull()]
        [object]$SCCMAPI,

        [Parameter(Mandatory, ParameterSetName = 'ByName', Position = 0)]
        [string]$Name,

        [Parameter(Mandatory, ParameterSetName = 'ByResourceID')]
        [int[]]$ResourceID,

        [int]$BatchSize = 50
    )
    Process {
        if ($PSCmdlet.ParameterSetName -eq 'ByName') {
            $sFilter = ConvertTo-SCCMODataFilter -Property 'Name' -Pattern $Name
            return Invoke-SCCMRestMethod -SCCMAPI $SCCMAPI -Class 'SMS_R_System' -Filter $sFilter
        }
        # ByResourceID: chunk into OR'd batches.
        if ($ResourceID.Count -eq 0) { return @() }
        $aResult = @()
        for ($iOffset = 0; $iOffset -lt $ResourceID.Count; $iOffset += $BatchSize) {
            $iEnd = [Math]::Min($iOffset + $BatchSize - 1, $ResourceID.Count - 1)
            $aBatch = $ResourceID[$iOffset..$iEnd]
            $sFilter = "(" + (($aBatch | ForEach-Object { "ResourceID eq $_" }) -join " or ") + ")"
            $aResult += @(Invoke-SCCMRestMethod -SCCMAPI $SCCMAPI -Class 'SMS_R_System' -Filter $sFilter)
        }
        return $aResult
    }
}
