function Get-IMCDevicePhysicsPort {
    <#
    .SYNOPSIS
        Gets physical ports for a device in IMC

    .DESCRIPTION
        Retrieves physical port information for a device in HPE IMC.
        Can optionally filter by interface index to return a single port.

    .PARAMETER HPEIMCAPI
        The IMC API connection object. Defaults to $Global:HPEIMCAPI.

    .PARAMETER deviceId
        The device ID.

    .PARAMETER ifIndex
        Optional interface index to filter a specific port.

    .OUTPUTS
        [Object[]]. Physical port data, or a single port if ifIndex is specified.

    .EXAMPLE
        $ports = Get-IMCDevicePhysicsPort -deviceId "42"

    .EXAMPLE
        $port = Get-IMCDevicePhysicsPort -deviceId "42" -ifIndex "1"

    .NOTES
        Author  : Loïc Ade
        Version : 1.0.0
    #>

    Param(
        [object]$HPEIMCAPI,
        [Parameter(Mandatory, Position = 0)]
        [string]$deviceId,
        [Parameter(Position = 1)]
        [string]$ifIndex
    )
    Begin {
        $oHPEIMCAPI = if ($HPEIMCAPI) { $HPEIMCAPI } else { $Global:HPEIMCAPI }
    }
    Process {
        $hParam = @{
            deviceId = $deviceId
        }
        $hResult = $oHPEIMCAPI.CallAPIGet("vlan/physicsPorts/{deviceId}", $hParam)
        if ($hResult) {
            $aPorts = $hResult.physicsPort
            if ($ifIndex) {
                return $hResult.physicsPort | Where-Object { $_.ifIndex -eq $ifIndex }
            } else {
                return $aPorts
            }
        } else {
            return $null
        }
    }
}