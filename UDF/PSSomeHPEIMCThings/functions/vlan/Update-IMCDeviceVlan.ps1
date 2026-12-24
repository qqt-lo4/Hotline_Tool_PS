function Update-IMCDeviceVlan {
    <#
    .SYNOPSIS
        Updates a VLAN on a device in IMC

    .DESCRIPTION
        Updates VLAN configuration (name and status) on a device in HPE IMC
        using a PUT API call.

    .PARAMETER HPEIMCAPI
        The IMC API connection object. Defaults to $Global:HPEIMCAPI.

    .PARAMETER devId
        The device ID.

    .PARAMETER vlanId
        The VLAN ID to update.

    .PARAMETER vlanName
        The new VLAN name.

    .PARAMETER vlanStatus
        The VLAN status (1 = active, 2 = suspended). Default: 1.

    .OUTPUTS
        [Object]. API response from IMC.

    .EXAMPLE
        Update-IMCDeviceVlan -devId "42" -vlanId 100 -vlanName "Management"

    .NOTES
        Author  : Loïc Ade
        Version : 1.0.0
    #>

    Param(
        [object]$HPEIMCAPI,
        [Parameter(Mandatory, Position = 0)]
        [string]$devId,
        [int]$vlanId,
        [string]$vlanName,
        [ValidateRange(1, 2)]
        [int]$vlanStatus = 1
    )
    Begin {
        $oHPEIMCAPI = if ($HPEIMCAPI) { $HPEIMCAPI } else { $Global:HPEIMCAPI }
        $hBody = @{
            vlanId = $vlanId
            vlanName = $vlanName
            vlanStatus = $vlanStatus
        }
    }
    Process {
        return $oHPEIMCAPI.CallAPI("vlan", "Put", @{devId = $devId}, $hBody)
    }
}