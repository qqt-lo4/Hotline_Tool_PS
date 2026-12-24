function Get-IMCDevicePortVlan {
    <#
    .SYNOPSIS
        Gets VLAN assignments for a specific port on a device in IMC

    .DESCRIPTION
        Retrieves the VLANs assigned to a specific interface port on a device
        in HPE IMC. Supports pagination.

    .PARAMETER HPEIMCAPI
        The IMC API connection object. Defaults to $Global:HPEIMCAPI.

    .PARAMETER devId
        The device ID.

    .PARAMETER ifIndex
        The interface index of the port.

    .PARAMETER start
        Pagination start index (default: 0).

    .PARAMETER size
        Pagination page size (default: 10).

    .PARAMETER total
        Return total count only.

    .OUTPUTS
        [Object]. Port VLAN data from IMC.

    .EXAMPLE
        $portVlans = Get-IMCDevicePortVlan -devId "42" -ifIndex "1" -size 100

    .NOTES
        Author  : Loïc Ade
        Version : 1.0.0
    #>

    Param(
        [object]$HPEIMCAPI,
        [Parameter(Mandatory, Position = 0)]
        [string]$devId,
        [Parameter(Mandatory, Position = 1)]
        [string]$ifIndex,
        [int]$start = 0,
        [int]$size = 10,
        [bool]$total = $false
    )
    Begin {
        $oHPEIMCAPI = if ($HPEIMCAPI) { $HPEIMCAPI } else { $Global:HPEIMCAPI }
        $hParam = Get-FunctionParameters -RemoveParam "HPEIMCAPI"    
    }
    Process {
        return $oHPEIMCAPI.CallAPIGet("vlan/portvlan", $hParam)
    }
}