function Connect-McAfee_ProjectAPI {
    $hePOAPI = Get-ConnectionInfo -Name "McAfee"
    if ($hePOAPI) {
        Connect-ePOAPI @hePOAPI -IgnoreSSLError -GlobalVar
        return New-DialogResultAction "Validate" -Value $hePOAPI
    } else {
        Write-Host "Authentication canceled" -ForegroundColor Red
        return New-DialogResultAction "Cancel"
    }
}
Set-Alias "Connect-IP_RangeToTrellixOnPrem" "Connect-McAfee_ProjectAPI"
