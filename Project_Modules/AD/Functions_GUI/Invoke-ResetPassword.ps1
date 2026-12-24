function Invoke-ResetPassword {
    Param(
        [Parameter(Mandatory, Position = 0)]
        [object]$User
    )
    $NewPassword = Read-NewPassword -HeaderQuestion "Please type a new password for $($User.name.ToString().Trim())" `
                                    -RepeatQuestion "Please type again the password"
    $oConnectInfo = Get-ConnectionInfo -Name "ADRW" 
    $bMustChangePassword = Invoke-YesNoCLIDialog -Message "Do you want to force the user to change password?"
    try {
        $oCredential = New-Object System.Management.Automation.PSCredential($oConnectInfo.Username, $oConnectInfo.Password)
        Reset-ADUserPassword -User $User -Credential $oCredential -Password $NewPassword -MustChangePassword:($bMustChangePassword -eq "Yes") | Out-Null
        Show-ShortMessage -Message "Password changed successfully" -MessageColor DarkGreen
        return New-DialogResultAction -Action "Refresh"
    } catch {
        Show-ShortMessage -Message $_.Exception.InnerException.Message -MessageColor Red -SeparatorColor Red
    }
}
