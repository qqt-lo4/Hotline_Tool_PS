function Get-SCCMResourceNetworkAdapter {
    <#
    .SYNOPSIS
        Retrieves network adapters for an SCCM resource

    .DESCRIPTION
        Queries the SCCM AdminService API for SMS_G_System_NETWORK_ADAPTER objects
        associated with a given resource ID. Returns only adapters that have a MAC address.

    .PARAMETER SCCMAPI
        The SCCM API connection object (from Connect-SCCMAPI). Defaults to $Global:SCCMAPI.

    .PARAMETER ResourceId
        The SCCM resource ID of the computer to query.

    .OUTPUTS
        [PSCustomObject[]]. Network adapter objects with MAC addresses.

    .EXAMPLE
        Get-SCCMResourceNetworkAdapter -ResourceId "16777220"

    .NOTES
        Author  : Loïc Ade
        Version : 1.0.0
    #>

    Param(
        [AllowNull()]
        [object]$SCCMAPI,
        [Parameter(Mandatory)]
        [string]$ResourceId
    )
    Process {
        # Navigation-property URL (no OData filter): pass the full
        # path as the Class argument; Invoke-SCCMRestMethod just
        # concatenates onto BaseURL.
        $aAdapters = Invoke-SCCMRestMethod -SCCMAPI $SCCMAPI `
            -Class "SMS_R_System($ResourceId)/SMS_G_System_NETWORK_ADAPTER"
        return $aAdapters | Where-Object { $null -ne $_.MACAddress }
    }
}