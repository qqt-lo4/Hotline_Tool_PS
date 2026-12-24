function Connect-SCCM_ProjectAPI {
    $hSCCMAPI = Get-ConnectionInfo -Name "SCCM"
    if ($hSCCMAPI) {
        Connect-SCCMAPI @hSCCMAPI -IgnoreSSLError -GlobalVar
        return New-DialogResultAction "Validate" -Value $hSCCMAPI
    } else {
        Write-Host "Authentication canceled" -ForegroundColor Red
        return New-DialogResultAction "Cancel"
    }
}
Set-Alias -Name "Connect-ADUserToSCCMPrimaryDevice" -Value "Connect-SCCM_ProjectAPI"
Set-Alias -Name "Connect-ADComputerToSCCMPrimaryUser" -Value "Connect-SCCM_ProjectAPI"
