function Set-ADObjectEnableDisable_GUI {
    Param(
        [Parameter(Mandatory, Position = 0)]
        [object]$ADObject
    )

    $oConnectInfo = Get-ConnectionInfo -Name "ADRW" 

    try {
        $oCredential = New-Object System.Management.Automation.PSCredential($oConnectInfo.Username, $oConnectInfo.Password)
        $sMessage = if (Test-ADObjectEnabled -ADObject $ADObject) {
            Disable-ADObject -ADObject $ADObject -Credential $oCredential
            "$($ADObject.name) is now disabled!"
        } else {
            Enable-ADObject -ADObject $ADObject -Credential $oCredential
            "$($ADObject.name) is now enabled!"
        }
        Show-ShortMessage -Message $sMessage -MessageColor DarkGreen
        return New-DialogResultAction -Action "Refresh"
    } catch {
        Show-ShortMessage -Message $_.Exception.InnerException.Message -MessageColor Red -SeparatorColor Red
    }
}
