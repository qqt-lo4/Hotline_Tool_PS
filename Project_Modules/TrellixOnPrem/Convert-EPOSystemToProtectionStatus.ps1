function Convert-EPOSystemToProtectionStatus {
    Param(
        [Parameter(Mandatory, Position = 0)]
        [object]$Object
    )
    $hePOAPI = Get-ConnectionInfo -Name "McAfee"
    if ($hePOAPI) {
        Connect-ePOAPI @hePOAPI -IgnoreSSLError -GlobalVar
        $oResult = Get-EPOSystemProtectionStatus -Name (Get-EPOSystem_ObjectName $Object)
        foreach ($oSystem in $oResult) {
            $oResult.PSTypeNames.Insert(0, "EPOSystem")
            $oResult
        }
    } else {
        Write-Host "Authentication canceled" -ForegroundColor Red
        return @{
            Type = "Action"
            Action = "Back"
        }
    }
}
