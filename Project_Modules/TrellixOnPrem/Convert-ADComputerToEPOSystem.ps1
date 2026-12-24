function Convert-ADComputerToEPOSystem {
    Param(
        [Parameter(Mandatory, Position = 0)]
        [object]$Object
    )
    $oDialogResultConnect = Connect-McAfee_ProjectAPI
    if ($oDialogResultConnect.PSTypeNames[0] -eq "DialogResult.Action.Validate") {
        $hAPI = $oDialogResultConnect.Value
        Connect-ePOAPI @hAPI -IgnoreSSLError -GlobalVar
        $oResult = Get-EPOSystemInfo -Name $Object.Name
        foreach ($oSystem in $oResult) {
            $oResult.PSTypeNames.Insert(0, "EPOSystem")
        }
        return $oResult
    } else {
        throw "You are not connected to ePO"
    }
}
