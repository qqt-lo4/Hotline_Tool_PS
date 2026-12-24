function Convert-EPOSystemToTasks {
    Param(
        [Parameter(Mandatory, Position = 0)]
        [object]$Object
    )
    $hePOAPI = Get-ConnectionInfo -Name "McAfee"
    if ($hePOAPI) {
        Connect-ePOAPI @hePOAPI -IgnoreSSLError -GlobalVar
        $sSystemName = Get-EPOSystem_ObjectName $Object
        $aTasks = Get-EPOComputerAppliedTasks -Computer $sSystemName
        foreach ($oTask in $aTasks) {
            $oTask.PSTypeNames.Insert(0, "EPOSystemTask")
        }
        $hResult = @{
            "EPOLeafNode.NodeName" = $sSystemName
            "EPOLeafNode.LastUpdate" = $Object."EPOLeafNode.LastUpdate"
            Tasks = $aTasks
        }
        $hResult.PSTypeNames.Insert(0, "EPOSystemTasks")
        return $hResult
    } else {
        Write-Host "Authentication canceled" -ForegroundColor Red
        return @{
            Type = "Action"
            Action = "Back"
        }
    }
}
