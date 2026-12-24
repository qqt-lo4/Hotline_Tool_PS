function Get-IMCDeviceView {
    <#
    .SYNOPSIS
        Gets the views associated with a device in IMC

    .DESCRIPTION
        Retrieves the view symbols (Custom View, IP View) associated with a
        specific device in HPE IMC. Can filter by view type.

    .PARAMETER HPEIMCAPI
        The IMC API connection object. Defaults to $Global:HPEIMCAPI.

    .PARAMETER id
        The device ID.

    .PARAMETER CustomView
        Return only Custom View entries.

    .PARAMETER IPView
        Return only IP View entries.

    .OUTPUTS
        [Object[]]. View symbol data for the device.

    .EXAMPLE
        $views = Get-IMCDeviceView -id 42 -CustomView

    .NOTES
        Author  : Loïc Ade
        Version : 1.0.0
    #>

    Param(
        [object]$HPEIMCAPI,
        [Parameter(Mandatory, Position = 0)]
        [int]$id,
        [switch]$CustomView,
        [switch]$IPView
    )
    Begin {
        $oHPEIMCAPI = if ($HPEIMCAPI) { $HPEIMCAPI } else { $Global:HPEIMCAPI }
    }
    Process {
        $aResult = $oHPEIMCAPI.CallAPIGet("plat/res/device/$id/viewSymbol").rsViewSymbol
        if ($CustomView -xor $IPView) {
            if ($CustomView) {
                return $aResult | Where-Object { $_.viewTypeStr -eq "Custom View" }
            }
            if ($IPView) { 
                return $aResult | Where-Object { $_.viewTypeStr -eq "IP View" }
            }
        } else {
            return $aResult
        }
    }
}