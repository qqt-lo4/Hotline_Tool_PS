function Convert-IPAddressToIMCDeviceLocation {
    Param(
        [Parameter(Mandatory, Position = 0)]
        [object]$Object
    )
    $oDialogResultConnect = Connect-HPEIMC_GUI
    if ($oDialogResultConnect.PSTypeNames[0] -eq "DialogResult.Action.Validate") {
        $hAPI = $oDialogResultConnect.Value
        Connect-HPEIMCAPI @hAPI -IgnoreSSLError -GlobalVar
        $sIP = $Object.ToString()
        $oResult = Get-NetworkDeviceInIMCInfo -Device $sIP
        return $oResult
    } else {
        throw "You are not connected to HPE IMC"
    }   
}