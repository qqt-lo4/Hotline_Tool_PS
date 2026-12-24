function Invoke-EPOAgentWakeUp_GUI {
    Param(
        [object]$ePOAPI,
        [Parameter(Mandatory, Position = 0)]
        [object]$EPOSystem
    )
    Begin {
        $oePOAPI = if ($ePOAPI) { $ePOAPI } else { $Global:ePOAPI }
        $sSystemName = Get-HotlineToolObjectName $EPOSystem
    }
    Process {
        Write-Host "Running Agent Wake Up on $sSystemName" -ForegroundColor Green
        $oWakeupResult = Invoke-EPOAgentWakeUp -ePOAPI $oePOAPI -names $sSystemName -fullProps -useAllHandlers
        Write-Host ""
        $sResult = $oWakeupResult.Value | Remove-EmptyString
        if ($oWakeupResult.Success) {
            Show-ShortMessage -Message $sResult -MessageColor Green
        } else {
            Show-ShortMessage -Message $sResult -MessageColor Red -SeparatorColor Red
        }
    }
}