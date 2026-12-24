function Get-NetworkDeviceInIMCInfo {
    <#
    .SYNOPSIS
        Gets detailed network location info for a device in IMC

    .DESCRIPTION
        Locates a network device in HPE IMC and returns comprehensive information
        including the connected switch, port, port description, and VLAN details.

    .PARAMETER HPEIMCAPI
        The IMC API connection object. Defaults to $Global:HPEIMCAPI.

    .PARAMETER Device
        The device identifier: MAC address, IP address, or DNS name.

    .OUTPUTS
        [PSCustomObject]. Device location info with Switch, Port, PortDescription, PortVlan, etc.

    .EXAMPLE
        $info = Get-NetworkDeviceInIMCInfo "10.0.0.50"

    .NOTES
        Author  : Loïc Ade
        Version : 1.0.0
    #>

    Param(
        [object]$HPEIMCAPI,
        [Parameter(Mandatory, Position = 0)]
        [string]$Device
    )
    Begin {
        $oHPEIMCAPI = if ($HPEIMCAPI) { $HPEIMCAPI } else { $Global:HPEIMCAPI }
    }
    Process {
        $hResult = [ordered]@{}
        Write-Progress "Looking for device"
        $oDevice = Search-NetworkDeviceInIMC -Device $Device -HPEIMCAPI $oHPEIMCAPI
        if ($oDevice) {
            $hResult.Device = $Device
            $hResult.ConnectedOnDevice = Get-IMCResourceDevice -HPEIMCAPI $oHPEIMCAPI -id $oDevice.realtimeLocation.deviceId
            $hResult.ConnectedOnPort = Get-IMCDeviceInterface -HPEIMCAPI $oHPEIMCAPI -id $oDevice.realtimeLocation.deviceId -ifIndex $oDevice.realtimeLocation.ifIndex
            $hResult.PortVlan = (Get-IMCDevicePortVlan $oDevice.realtimeLocation.deviceId $oDevice.realtimeLocation.ifIndex -size 100 -HPEIMCAPI $oHPEIMCAPI).vlan
            $hResult.Switch = $hResult.ConnectedOnDevice.ip
            $hResult.Port = $hResult.ConnectedOnPort.ifDescription
            $hResult.PortDescription = $hResult.ConnectedOnPort.ifAlias
            Write-Progress "Looking for device" -Completed
            $oResult = [pscustomobject]$hResult
            $oResult.PSObject.TypeNames.Insert(0, "Device Location")
            $oResult.PSObject.TypeNames.Insert(0, "IMC Device Location")
            return $oResult
        } else {
            Write-Progress "Looking for device" -Completed
            return $null
        }
    }
}