function Unlock-User_GUI {
    Param(
        [Parameter(Mandatory)]
        [object]$User
    )

    $oConnectInfo = Get-ConnectionInfo -Name "ADRW" 

    try {
        $oCredential = New-Object System.Management.Automation.PSCredential($oConnectInfo.Username, $oConnectInfo.Password)
        Unlock-User -User $User -Credential $oCredential
        Show-ShortMessage -Message "User unlocked !" -MessageColor DarkGreen
        return New-DialogResultAction -Action "Refresh"
    } catch {
        Show-ShortMessage -Message $_.Exception.InnerException.Message -MessageColor Red -SeparatorColor Red
    }
}
