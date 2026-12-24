function Connect-CP_EPM_OnPrem_ProjectAPI {
    $hCPEPMMgmt = Get-ConnectionInfo -Name "CP_EPM_OnPrem"
    if ($hCPEPMMgmt) {
        Connect-ePOAPI @hCPEPMMgmt -IgnoreSSLError -GlobalVar
        return New-DialogResultAction "Validate" -Value $hCPEPMMgmt
    } else {
        Write-Host "Authentication canceled" -ForegroundColor Red
        return New-DialogResultAction "Cancel"
    }
}
Set-Alias "Connect-ADComputerToCheckPointEPSOnPrem" "Connect-CP_EPM_OnPrem_ProjectAPI"
