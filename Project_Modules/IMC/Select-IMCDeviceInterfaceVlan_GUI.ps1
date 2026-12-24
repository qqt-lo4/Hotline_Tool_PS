function Select-IMCDeviceInterfaceVlan_GUI {
    Param(
        [object]$HPEIMCAPI,
        [Parameter(Mandatory, Position = 0, ParameterSetName = "devId")]
        [string]$devId,
        [Parameter(Mandatory, Position = 0, ParameterSetName = "devIP")]
        [string]$devIP
    )
    if ($PSCmdlet.ParameterSetName -eq "devIP") {
        $oDevice = Search-IMCDevice -HPEIMCAPI $oHPEIMCAPI -Device $devIP
        if ($oDevice) {
            $hParam.devId = $oDevice.device.id
        } else {
            return $null
        }
    }

}