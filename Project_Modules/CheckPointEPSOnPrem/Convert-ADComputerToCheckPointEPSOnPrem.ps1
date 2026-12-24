function Convert-ADComputerToCheckPointEPSOnPrem {
    Param(
        [Parameter(Mandatory, Position = 0)]
        [object]$Object
    )
    $oDialogResultConnect = Connect-CP_EPM_OnPrem_ProjectAPI
    if ($oDialogResultConnect.PSTypeNames[0] -eq "DialogResult.Action.Validate") {
        $hAPI = $oDialogResultConnect.Value
        Connect-EPSAPI @hAPI -IgnoreSSLError -GlobalVar
        $oResult = Get-EPSComputer -Name $Object.Name
        foreach ($oSystem in $oResult) {
            $oResult.PSTypeNames.Insert(0, "CheckPoint EPS OnPrem")
        }
        return $oResult
    } else {
        throw "You are not connected to Check Point Endpoint Management On-Premise"
    }
}
