function Remove-AllOldChromeDrivers {
    <#
    .SYNOPSIS
        Forcefully removes all obsolete ChromeDriver installations to eliminate conflicts.

    .DESCRIPTION
        This function searches and removes ALL obsolete ChromeDriver installations that interfere
        with the new installation, including those hidden in system locations. It searches standard
        locations, PATH directories, PowerShell modules, NuGet packages, and common development folders.
        ChromeDriver versions with major version < 100 are considered obsolete.

    .PARAMETER Force
        Forces deletion without asking for confirmation.

    .PARAMETER KeepVersion
        Specific version string to keep (e.g., "138.0.7204.49").

    .OUTPUTS
        [PSCustomObject[]]
        Returns an array of valid (non-obsolete) driver objects.

    .EXAMPLE
        Remove-AllOldChromeDrivers -Force
        Removes all obsolete drivers without confirmation.

    .EXAMPLE
        Remove-AllOldChromeDrivers -KeepVersion "138.0.7204.49"
        Keeps only the specified version.

    .NOTES
        Author  : Loïc Ade
        Version : 1.0.0
    #>
    
    [CmdletBinding()]
    param(
        [Parameter(Mandatory=$false)]
        [switch]$Force,
        
        [Parameter(Mandatory=$false)]
        [string]$KeepVersion
    )
    
    Write-Host "🧹 Exhaustive search for obsolete ChromeDrivers..." -ForegroundColor Cyan
    
    # Extended locations to check
    $searchLocations = @(
        # Standard locations
        "${env:ProgramFiles}\ChromeDriver",
        "${env:ProgramFiles(x86)}\ChromeDriver",
        "${env:USERPROFILE}\ChromeDriver",
        "${env:LOCALAPPDATA}\ChromeDriver",
        "${env:APPDATA}\ChromeDriver",
        "${env:TEMP}",
        "${env:SystemRoot}\System32",
        "${env:SystemRoot}\SysWOW64",
        
        # PowerShell and module locations
        "${env:ProgramFiles}\PowerShell\Modules",
        "${env:USERPROFILE}\Documents\PowerShell\Modules",
        "${env:ProgramFiles}\WindowsPowerShell\Modules",
        "${env:USERPROFILE}\Documents\WindowsPowerShell\Modules",
        
        # Possible Selenium locations
        "${env:USERPROFILE}\.nuget\packages",
        "${env:ProgramFiles}\Selenium",
        "${env:LOCALAPPDATA}\Selenium",
        
        # Common development folders
        "C:\Tools",
        "C:\Selenium",
        "C:\WebDriver",
        "C:\chromedriver"
    )
    
    # Add all PATH directories
    $pathDirs = $env:PATH -split ';' | Where-Object { $_ -and $_ -ne "" }
    $searchLocations += $pathDirs
    
    # Remove duplicates and verify existence
    $searchLocations = $searchLocations | Sort-Object -Unique | Where-Object { Test-Path $_ -ErrorAction SilentlyContinue }
    
    Write-Host "🔍 Searching in $($searchLocations.Count) locations..." -ForegroundColor Yellow
    
    $foundDrivers = @()
    
    foreach ($location in $searchLocations) {
        try {
            # Recursive search with limited depth for performance
            $drivers = Get-ChildItem -Path $location -Filter "chromedriver.exe" -Recurse -Depth 3 -ErrorAction SilentlyContinue
            
            foreach ($driver in $drivers) {
                try {
                    $version = & $driver.FullName --version 2>$null
                    $versionString = if ($version) { $version.Trim() } else { "UNKNOWN" }
                    
                    # Determine if this is an obsolete driver
                    $isObsolete = $false
                    if ($version -match 'ChromeDriver (\d+)\.') {
                        $majorVersion = [int]$matches[1]
                        $isObsolete = $majorVersion -lt 100  # Consider < v100 as obsolete
                    } else {
                        $isObsolete = $true  # Unknown version = obsolete
                    }
                    
                    # If KeepVersion specified, check if this is the one to keep
                    $shouldKeep = $false
                    if ($KeepVersion -and $version -match $KeepVersion) {
                        $shouldKeep = $true
                        $isObsolete = $false
                    }
                    
                    $foundDrivers += [PSCustomObject]@{
                        Path = $driver.FullName
                        Directory = $driver.Directory.FullName
                        Version = $versionString
                        IsObsolete = $isObsolete
                        ShouldKeep = $shouldKeep
                        LastModified = $driver.LastWriteTime
                        Size = $driver.Length
                        CanDelete = $true
                    }
                    
                } catch {
                    # Corrupted or inaccessible driver
                    $foundDrivers += [PSCustomObject]@{
                        Path = $driver.FullName
                        Directory = $driver.Directory.FullName
                        Version = "CORRUPTED"
                        IsObsolete = $true
                        ShouldKeep = $false
                        LastModified = $driver.LastWriteTime
                        Size = $driver.Length
                        CanDelete = $true
                    }
                }
            }
        } catch {
            # Cannot access directory, continue
            continue
        }
    }
    
    # Remove duplicates based on path
    $uniqueDrivers = $foundDrivers | Sort-Object Path -Unique
    
    if ($uniqueDrivers.Count -eq 0) {
        Write-Host "✅ No ChromeDriver found" -ForegroundColor Green
        return @()
    }
    
    Write-Host "`n📋 ChromeDrivers detected ($($uniqueDrivers.Count)):" -ForegroundColor Cyan
    
    $obsoleteDrivers = @()
    $validDrivers = @()
    
    foreach ($driver in $uniqueDrivers) {
        $status = if ($driver.Version -eq "CORRUPTED") { "❌" } 
                 elseif ($driver.IsObsolete) { "🗑️" }
                 elseif ($driver.ShouldKeep) { "✅ [KEEP]" }
                 else { "✅" }
        
        Write-Host "  $status $($driver.Path)" -ForegroundColor Gray
        Write-Host "     Version: $($driver.Version)" -ForegroundColor DarkGray
        Write-Host "     Modified: $($driver.LastModified)" -ForegroundColor DarkGray
        
        if ($driver.IsObsolete -and -not $driver.ShouldKeep) {
            $obsoleteDrivers += $driver
        } else {
            $validDrivers += $driver
        }
    }
    
    if ($obsoleteDrivers.Count -eq 0) {
        Write-Host "`n✅ No obsolete ChromeDriver found" -ForegroundColor Green
        return $validDrivers
    }
    
    Write-Host "`n🗑️ Obsolete ChromeDrivers to remove ($($obsoleteDrivers.Count)):" -ForegroundColor Red
    foreach ($driver in $obsoleteDrivers) {
        $reason = if ($driver.Version -eq "CORRUPTED") { "(corrupted)" } else { "(obsolete)" }
        Write-Host "  ❌ $($driver.Path) $reason" -ForegroundColor Red
    }
    
    if ($validDrivers.Count -gt 0) {
        Write-Host "`n✅ Valid ChromeDrivers to keep ($($validDrivers.Count)):" -ForegroundColor Green
        foreach ($driver in $validDrivers) {
            Write-Host "  ✅ $($driver.Path) - $($driver.Version)" -ForegroundColor Green
        }
    }
    
    # Ask for confirmation unless Force
    if (-not $Force) {
        Write-Host "`n⚠️ WARNING: This operation will delete $($obsoleteDrivers.Count) obsolete ChromeDriver file(s)" -ForegroundColor Yellow
        $confirmation = Read-Host "Confirm deletion? (y/N)"
        if ($confirmation -notmatch '^[yY]') {
            Write-Host "❌ Deletion cancelled" -ForegroundColor Yellow
            return $validDrivers
        }
    }
    
    # Proceed with deletion
    Write-Host "`n🗑️ Deleting..." -ForegroundColor Cyan
    $removedCount = 0
    $errorCount = 0
    
    foreach ($driver in $obsoleteDrivers) {
        try {
            # Try to delete the file
            Remove-Item -Path $driver.Path -Force -ErrorAction Stop
            Write-Host "  ✅ Removed: $($driver.Path)" -ForegroundColor Green
            $removedCount++
        } catch {
            Write-Host "  ❌ Error: $($driver.Path) - $($_.Exception.Message)" -ForegroundColor Red
            $errorCount++
            
            # Try with elevated permissions if it's an access issue
            if ($_.Exception.Message -match "accès|access|permission") {
                try {
                    takeown /F $driver.Path /A > $null 2>&1
                    icacls $driver.Path /grant Administrators:F > $null 2>&1
                    Remove-Item -Path $driver.Path -Force -ErrorAction Stop
                    Write-Host "  ✅ Removed with elevated permissions: $($driver.Path)" -ForegroundColor Green
                    $removedCount++
                    $errorCount--
                } catch {
                    Write-Host "  ❌ Failed even with elevated permissions: $($driver.Path)" -ForegroundColor Red
                }
            }
        }
    }
    
    Write-Host "`n📊 Cleanup summary:" -ForegroundColor Cyan
    Write-Host "  Removed: $removedCount" -ForegroundColor Green
    Write-Host "  Errors: $errorCount" -ForegroundColor Red
    Write-Host "  Kept: $($validDrivers.Count)" -ForegroundColor Gray
    
    if ($removedCount -gt 0) {
        Write-Host "`n💡 Recommended actions:" -ForegroundColor Cyan
        Write-Host "  1. Restart PowerShell to refresh the PATH" -ForegroundColor Yellow
        Write-Host "  2. Test with: Test-SeleniumPrerequisites" -ForegroundColor Yellow
        Write-Host "  3. If issue persists, run: Install-SeleniumPrerequisites -Force" -ForegroundColor Yellow
    }
    
    return $validDrivers
}
