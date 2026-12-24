function Connect-LAPS_ProjectAPI {
    $hLAPS = Get-ConnectionInfo -Name "LAPS"
    if ($hLAPS) {
        return New-DialogResultAction "Validate" -Value $hLAPS
    } else {
        Write-Host "Authentication canceled" -ForegroundColor Red
        return New-DialogResultAction "Cancel"
    }
}
