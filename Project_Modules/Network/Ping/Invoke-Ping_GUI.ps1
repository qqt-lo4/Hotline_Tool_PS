function Invoke-Ping_GUI {
    Param(
        [Parameter(Mandatory, Position = 0)]
        [object]$Computer
    )
    $sComputer = if ($Computer -is [string]) {
        $Computer
    } else {
        $Computer.name
    }
    if (Resolve-DnsName $sComputer -ErrorAction SilentlyContinue) {
        &ping $sComputer | Out-Host
    } else {
        Write-Host "No DNS resolution for $($sComputer)" -ForegroundColor DarkRed
    }
}
