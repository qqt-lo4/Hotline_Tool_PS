function Get-SCCMConfigurationBaseline {
    <#
    .SYNOPSIS
        Retrieves SCCM Configuration Baselines.

    .DESCRIPTION
        Queries SMS_ConfigurationBaselineInfo by CI_ID or display
        name pattern. Without filter, returns every baseline in the
        site.

    .PARAMETER SCCMAPI
        SCCM connection. Defaults to $Global:SCCMAPI.

    .PARAMETER CIID
        One or more exact baseline CI_IDs. Array form is fan-batched
        into OR'd OData filters.

    .PARAMETER Name
        Wildcard pattern matched against LocalizedDisplayName.

    .PARAMETER BatchSize
        Maximum number of CIID values per OData request when the
        caller passes an array. Default: 50.

    .OUTPUTS
        [PSCustomObject[]] - SMS_ConfigurationBaselineInfo rows.

    .EXAMPLE
        Get-SCCMConfigurationBaseline -CIID 16842764

    .EXAMPLE
        Get-SCCMConfigurationBaseline -CIID @(16842764, 16842765, 16842766)

    .EXAMPLE
        Get-SCCMConfigurationBaseline -Name 'Hardening-*'

    .NOTES
        Author  : Loic Ade
        Version : 1.1.0

        1.1.0 (2026-06-05, Loic Ade) - Accept int[] for -CIID with
                             chunked OR'd OData filters via
                             -BatchSize. Lets
                             Get-SCCMEffectiveBaseline batch the
                             baseline-metadata pass instead of one
                             round-trip per baseline.

        1.0.0 (2026-05-29, Loic Ade) - Initial version.
    #>
    [CmdletBinding(DefaultParameterSetName = 'All')]
    Param(
        [AllowNull()]
        [object]$SCCMAPI,

        [Parameter(Mandatory, ParameterSetName = 'ByCIID')]
        [int[]]$CIID,

        [Parameter(Mandatory, ParameterSetName = 'ByName')]
        [string]$Name,

        [int]$BatchSize = 50
    )
    Process {
        if ($PSCmdlet.ParameterSetName -eq 'ByName') {
            $sFilter = ConvertTo-SCCMODataFilter -Property 'LocalizedDisplayName' -Pattern $Name
            return Invoke-SCCMRestMethod -SCCMAPI $SCCMAPI -Class 'SMS_ConfigurationBaselineInfo' -Filter $sFilter
        }
        if ($PSCmdlet.ParameterSetName -eq 'All') {
            return Invoke-SCCMRestMethod -SCCMAPI $SCCMAPI -Class 'SMS_ConfigurationBaselineInfo'
        }
        # ByCIID: chunk into OR'd batches.
        if ($CIID.Count -eq 0) { return @() }
        $aResult = @()
        for ($iOffset = 0; $iOffset -lt $CIID.Count; $iOffset += $BatchSize) {
            $iEnd = [Math]::Min($iOffset + $BatchSize - 1, $CIID.Count - 1)
            $aBatch = $CIID[$iOffset..$iEnd]
            $sFilter = "(" + (($aBatch | ForEach-Object { "CI_ID eq $_" }) -join " or ") + ")"
            $aResult += @(Invoke-SCCMRestMethod -SCCMAPI $SCCMAPI -Class 'SMS_ConfigurationBaselineInfo' -Filter $sFilter)
        }
        return $aResult
    }
}
