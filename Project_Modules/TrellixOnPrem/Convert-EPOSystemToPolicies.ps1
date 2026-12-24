function Convert-EPOSystemToPolicies {
    Param(
        [Parameter(Mandatory, Position = 0)]
        [object]$Object
    )
    $hePOAPI = Get-ConnectionInfo -Name "McAfee"
    if ($hePOAPI) {
        Connect-ePOAPI @hePOAPI -IgnoreSSLError -GlobalVar
        $sSystemName = Get-EPOSystem_ObjectName $Object
        $aPolicies = Get-EPOComputerAppliedPolicies -Computer $sSystemName
        foreach ($oPolicy in $aPolicies) {
            $oPolicy.PSTypeNames.Insert(0, "EPOPolicy")
        }
        $hResult = @{
            "EPOLeafNode.NodeName" = $sSystemName
            "EPOLeafNode.LastUpdate" = $Object."EPOLeafNode.LastUpdate"
            Policies = $aPolicies
        }
        $hResult.PSTypeNames.Insert(0, "EPOSystemPolicies")
        return $hResult
    } else {
        Write-Host "Authentication canceled" -ForegroundColor Red
        return @{
            Type = "Action"
            Action = "Back"
        }
    }
}
