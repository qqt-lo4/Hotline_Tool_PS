function Get-SCCMConfigurationItem {
    <#
    .SYNOPSIS
        Retrieves SCCM Configuration Items.

    .DESCRIPTION
        Queries SMS_ConfigurationItem by CI_ID or display-name
        pattern. Returns the raw CI rows (LocalizedDisplayName,
        CIType_ID, CIVersion, IsUserDefined, ...).

        With -IncludeSDMPackageXML, the helper switches to the
        AdminService key-path route ("SMS_ConfigurationItem(<id>)")
        which is the only form that loads lazy properties such as
        SDMPackageXML, LocalizedInformation, LocalizedEulas. The
        default $filter-based route returns these as $null.

        Configuration Baselines reference CIs; see
        Get-SCCMCIRelation to walk from a baseline to its CI list.

    .PARAMETER SCCMAPI
        SCCM connection. Defaults to $Global:SCCMAPI.

    .PARAMETER CIID
        Exact CI_ID.

    .PARAMETER Name
        Wildcard pattern matched against LocalizedDisplayName.

    .PARAMETER IncludeSDMPackageXML
        Force the key-path AdminService route so AdminService lazy
        properties (notably SDMPackageXML, which holds the DCM rule
        body and remediation scripts) come back populated. Only
        valid with -CIID (the key-path form requires a single key).

    .OUTPUTS
        [PSCustomObject[]] - SMS_ConfigurationItem rows.

    .EXAMPLE
        Get-SCCMConfigurationItem -CIID 16842901

    .EXAMPLE
        # Fetch the full CI including its DCM SDMPackageXML
        Get-SCCMConfigurationItem -CIID 17067811 -IncludeSDMPackageXML

    .NOTES
        Author  : Loic Ade
        Version : 1.1.0

        1.1.0 (2026-06-01, Loic Ade) - Add -IncludeSDMPackageXML
                             switch. Routes through Invoke-SCCMRestMethod
                             -Key so AdminService lazy properties get
                             loaded. The $filter form returns
                             SDMPackageXML as $null even with
                             $select=* - the key-path route is the
                             only one that materialises lazy props.

        1.0.0 (2026-05-29, Loic Ade) - Initial version.
    #>
    [CmdletBinding(DefaultParameterSetName = 'All')]
    Param(
        [AllowNull()]
        [object]$SCCMAPI,

        [Parameter(Mandatory, ParameterSetName = 'ByCIID')]
        [int]$CIID,

        [Parameter(Mandatory, ParameterSetName = 'ByName')]
        [string]$Name,

        [Parameter(ParameterSetName = 'ByCIID')]
        [switch]$IncludeSDMPackageXML
    )
    Process {
        if ($IncludeSDMPackageXML) {
            return Invoke-SCCMRestMethod -SCCMAPI $SCCMAPI `
                -Class 'SMS_ConfigurationItem' -Key $CIID
        }
        $sFilter = switch ($PSCmdlet.ParameterSetName) {
            'ByCIID' { "CI_ID eq $CIID" }
            'ByName' { ConvertTo-SCCMODataFilter -Property 'LocalizedDisplayName' -Pattern $Name }
            default  { $null }
        }
        return Invoke-SCCMRestMethod -SCCMAPI $SCCMAPI `
            -Class 'SMS_ConfigurationItem' -Filter $sFilter
    }
}
