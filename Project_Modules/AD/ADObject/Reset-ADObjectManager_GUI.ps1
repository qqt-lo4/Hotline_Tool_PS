function Reset-ADObjectManager_GUI {
    Param(
        [Parameter(Mandatory, Position = 0)]
        [object]$ADObject
    )
    $oConnectInfo = Get-ConnectionInfo -Name "ADRW" 
    try {
        $oCredential = New-Object System.Management.Automation.PSCredential($oConnectInfo.Username, $oConnectInfo.Password)
        Set-ADObjectManager -ADObject $ADObject -Credential $oCredential | Out-Null           
        $sObjectType = (Get-Culture).TextInfo.ToTitleCase($ADObject.PSTypeNames[0].SubString(2).ToLower())             
        Show-ShortMessage -Message "$sObjectType manager removed succesfully" -MessageColor Green
    } catch {
        Show-ShortMessage -Message $_.Exception.InnerException.Message -MessageColor Red -SeparatorColor Red
    }
    return New-DialogResultAction -Action "Refresh"
}
