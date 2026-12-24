function Get-ChromeDriverLocations {
    <#
    .SYNOPSIS
        Displays diagnostic information about all ChromeDriver installations on the system.

    .DESCRIPTION
        Diagnostic function to identify all ChromeDriver installations present on the system.
        Checks the PATH for chromedriver command, analyzes PATH environment variables for
        Chrome/Selenium/Driver-related entries, and calls Remove-AllOldChromeDrivers for
        a comprehensive search of all ChromeDriver locations.

    .OUTPUTS
        System.Object[]
        Returns an array of ChromeDriver installation objects from the comprehensive search.

    .EXAMPLE
        Get-ChromeDriverLocations
        Displays diagnostic information about all ChromeDriver installations and returns
        a list of found drivers.

    .NOTES
        Author  : Loïc Ade
        Version : 1.0.0
    #>
    
    Write-Host "🔍 Diagnosing ChromeDriver locations..." -ForegroundColor Cyan

    # Check for chromedriver command in PATH
    try {
        $pathDriver = Get-Command chromedriver -ErrorAction SilentlyContinue
        if ($pathDriver) {
            Write-Host "`n🎯 ChromeDriver in PATH:" -ForegroundColor Green
            Write-Host "  Path: $($pathDriver.Source)" -ForegroundColor Gray
            try {
                $version = & $pathDriver.Source --version 2>$null
                Write-Host "  Version: $version" -ForegroundColor Gray
            } catch {
                Write-Host "  Version: ERROR - $($_.Exception.Message)" -ForegroundColor Red
            }
        } else {
            Write-Host "`n❌ No ChromeDriver found in PATH" -ForegroundColor Red
        }
    } catch {
        Write-Host "`n❌ Error checking PATH: $($_.Exception.Message)" -ForegroundColor Red
    }

    # Check PATH environment variables
    Write-Host "`n📋 PATH analysis:" -ForegroundColor Cyan
    $pathEntries = $env:PATH -split ';' | Where-Object { $_ -like "*chrome*" -or $_ -like "*selenium*" -or $_ -like "*driver*" }
    if ($pathEntries.Count -gt 0) {
        foreach ($entry in $pathEntries) {
            $exists = Test-Path $entry -ErrorAction SilentlyContinue
            $icon = if ($exists) { "✅" } else { "❌" }
            Write-Host "  $icon $entry" -ForegroundColor Gray
        }
    } else {
        Write-Host "  ℹ️ No PATH entries related to ChromeDriver" -ForegroundColor Gray
    }

    # Call the comprehensive search function
    Write-Host "`n🔍 Full search..." -ForegroundColor Cyan
    $allDrivers = Remove-AllOldChromeDrivers -Force:$false
    
    return $allDrivers
}
