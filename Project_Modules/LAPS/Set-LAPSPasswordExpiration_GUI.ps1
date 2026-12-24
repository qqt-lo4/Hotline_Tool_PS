function Set-LAPSPasswordExpiration_GUI {
    Param(
        [Parameter(Mandatory, Position = 0)]
        [object]$ADComputerLAPS,
        [Parameter(ParameterSetName = "10m")]
        [switch]$TenMinutes,
        [Parameter(ParameterSetName = "1h")]
        [switch]$OneHour,
        [Parameter(ParameterSetName = "4h")]
        [switch]$FourHours,
        [Parameter(ParameterSetName = "1d")]
        [switch]$OneDay    
    )
    try {
        $oConnectionInfo = Get-ConnectionInfo -Name "LAPS"
        $PSBoundParameters.Remove("ADComputerLAPS") | Out-Null
        $dResult = if ($oConnectionInfo) {
            $oCredential = New-Object System.Management.Automation.PSCredential($oConnectionInfo.Username, $oConnectionInfo.Password)
            Set-LAPSPasswordExpiration -Credential $oCredential @PSBoundParameters -ADComputer $ADComputerLAPS.Computer
        } else {
            Set-LAPSPasswordExpiration @PSBoundParameters -ADComputer $ADComputerLAPS.Computer
        }
        $sMessage = @("Password expiration changed successfully", "New expiration: $($dResult.ToLocalTime().ToString())")
        Show-ShortMessage -Message $sMessage -MessageColor Green
        return New-DialogResultAction -Action "Refresh"
    } catch {
        Show-ShortMessage -Message "There was an error setting new expiration" -MessageColor Red -SeparatorColor Red
    }
}
