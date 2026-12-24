function Convert-ADComputerToIMCDeviceLocation {
    Param(
        [Parameter(Mandatory, Position = 0)]
        [object]$Object
    )
    $oDialogResultConnect = Connect-HPEIMC_GUI
    if ($oDialogResultConnect.PSTypeNames[0] -eq "DialogResult.Action.Validate") {
        $hAPI = $oDialogResultConnect.Value
        Connect-HPEIMCAPI @hAPI -IgnoreSSLError -GlobalVar
        $oResult = Get-NetworkDeviceInIMCInfo -Device $Object.Name
        return $oResult
    } else {
        throw "You are not connected to HPE IMC"
    }   
}