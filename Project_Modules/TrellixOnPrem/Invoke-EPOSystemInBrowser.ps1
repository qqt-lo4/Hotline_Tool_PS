function Invoke-EPOSystemInBrowser {
    Param(
        [Parameter(Mandatory, Position = 0)]
        [object]$EPOSystem
    )
    $hePOAPI = Get-ConnectionInfo -Name "McAfee"
    if ($hePOAPI) {
        $sAutoId = if ($EPOSystem."EPOLeafNode.AutoID") {
            $EPOSystem."EPOLeafNode.AutoID"
        } elseif ($EPOSystem."EPOComputerProperties.ParentID") {
            $EPOSystem."EPOComputerProperties.ParentID"
        } else {
            ""
        }
        if ($sAutoId -ne "") {
            $sUrl = "https://$($hePOAPI.Server):$($hePOAPI.Port)/core/orionNavigationLogin.do#/core/orionTableDetail.do?id=ComputerMgmt.computer.datasource&datasourceAttr=ComputerMgmt.computer.datasource&uid=$sAutoId&index=0&rt=epo.rt.computer"
            Invoke-Browser -Url $sUrl | Out-Null
        }
    }
}
