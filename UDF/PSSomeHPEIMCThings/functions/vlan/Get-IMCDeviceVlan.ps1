function Get-IMCDeviceVlan {
    <#
    .SYNOPSIS
        Gets VLANs configured on a device in IMC

    .DESCRIPTION
        Retrieves VLAN information for a device in HPE IMC. The device can be
        specified by ID or IP address. When using IP, the device is resolved first.

    .PARAMETER HPEIMCAPI
        The IMC API connection object. Defaults to $Global:HPEIMCAPI.

    .PARAMETER devId
        The device ID to query VLANs for.

    .PARAMETER devIP
        The device IP address (resolved to device ID automatically).

    .PARAMETER start
        Pagination start index (default: 0).

    .PARAMETER size
        Pagination page size (default: 10).

    .PARAMETER total
        Return total count only.

    .OUTPUTS
        [PSCustomObject]. VLAN data with "IMC Device Vlans" type name.

    .EXAMPLE
        $vlans = Get-IMCDeviceVlan -devId "42"

    .EXAMPLE
        $vlans = Get-IMCDeviceVlan -devIP "10.0.0.1"

    .NOTES
        Author  : Loïc Ade
        Version : 1.0.0
    #>

    Param(
        [object]$HPEIMCAPI,
        [Parameter(Mandatory, Position = 0, ParameterSetName = "devId")]
        [string]$devId,
        [Parameter(Mandatory, Position = 0, ParameterSetName = "devIP")]
        [string]$devIP,
        [int]$start = 0,
        [int]$size = 10,
        [bool]$total = $false
    )
    Begin {
        $oHPEIMCAPI = if ($HPEIMCAPI) { $HPEIMCAPI } else { $Global:HPEIMCAPI }
        $hParam = Get-FunctionParameters -RemoveParam @("HPEIMCAPI", "devIP")
        if ($PSCmdlet.ParameterSetName -eq "devIP") {
            $oDevice = Search-IMCDevice -HPEIMCAPI $oHPEIMCAPI -Device $devIP
            if ($oDevice) {
                $hParam.devId = $oDevice.device.id
            } else {
                return $null
            }
        }
    }
    Process {
        $oResult = $oHPEIMCAPI.CallAPIGet("vlan", $hParam)
        $oResult.PSObject.TypeNames.Insert(0, "IMC Device Vlans")
        return $oResult
    }
}