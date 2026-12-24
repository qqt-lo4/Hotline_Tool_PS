function Clear-OldChromeDrivers {
    <#
    .SYNOPSIS
        Cleans up old ChromeDriver installations to avoid version conflicts

    .DESCRIPTION
        Searches for and removes old ChromeDriver executables that could cause
        conflicts with the currently installed version. Scans common installation
        paths and PATH directories.

    .PARAMETER KeepLatest
        Keep only the most recent version and remove all others.

    .PARAMETER WhatIf
        Show what would be removed without actually deleting anything.

    .OUTPUTS
        None. Displays cleanup results to the console.

    .EXAMPLE
        Clear-OldChromeDrivers -WhatIf

    .EXAMPLE
        Clear-OldChromeDrivers -KeepLatest

    .NOTES
        Author  : Loïc Ade
        Version : 1.0.0
    #>
    
    [CmdletBinding()]
    param(
        [Parameter(Mandatory=$false)]
        [switch]$KeepLatest,
        
        [Parameter(Mandatory=$false)]
        [switch]$WhatIf
    )
    
    Write-Host "🧹 Searching for old ChromeDrivers..." -ForegroundColor Cyan
    
    # Possible ChromeDriver locations
    $searchPaths = @(
        "${env:ProgramFiles}\ChromeDriver",
        "${env:USERPROFILE}\ChromeDriver",
        "${env:LOCALAPPDATA}\ChromeDriver",
        "${env:TEMP}",
        "${env:ProgramFiles(x86)}\ChromeDriver"
    )
    
    # Add PATH directories
    $pathDirs = $env:PATH -split ';' | Where-Object { $_ -and (Test-Path $_) }
    $searchPaths += $pathDirs
    
    $foundDrivers = @()
    
    foreach ($searchPath in $searchPaths) {
        if (Test-Path $searchPath) {
            try {
                $drivers = Get-ChildItem -Path $searchPath -Filter "chromedriver.exe" -Recurse -ErrorAction SilentlyContinue
                foreach ($driver in $drivers) {
                    try {
                        $version = & $driver.FullName --version 2>$null
                        if ($version) {
                            $foundDrivers += @{
                                'Path' = $driver.FullName
                                'Directory' = $driver.Directory.FullName
                                'Version' = $version.Trim()
                                'LastWriteTime' = $driver.LastWriteTime
                                'Size' = $driver.Length
                            }
                        }
                    } catch {
                        # Corrupted or inaccessible driver
                        $foundDrivers += @{
                            'Path' = $driver.FullName
                            'Directory' = $driver.Directory.FullName
                            'Version' = 'CORRUPTED/INACCESSIBLE'
                            'LastWriteTime' = $driver.LastWriteTime
                            'Size' = $driver.Length
                        }
                    }
                }
            } catch {
                # Cannot access directory
                continue
            }
        }
    }
    
    # Remove duplicates (same path)
    $uniqueDrivers = $foundDrivers | Sort-Object Path -Unique
    
    if ($uniqueDrivers.Count -eq 0) {
        Write-Host "✅ No ChromeDriver found" -ForegroundColor Green
        return
    }
    
    Write-Host "📋 ChromeDrivers found ($($uniqueDrivers.Count)):" -ForegroundColor Cyan
    
    foreach ($driver in $uniqueDrivers) {
        $status = if ($driver.Version -eq 'CORRUPTED/INACCESSIBLE') { '❌' } else { '✅' }
        Write-Host "  $status $($driver.Path)" -ForegroundColor Gray
        Write-Host "     Version: $($driver.Version)" -ForegroundColor DarkGray
        Write-Host "     Modified: $($driver.LastWriteTime)" -ForegroundColor DarkGray
        Write-Host "     Size: $([math]::Round($driver.Size / 1MB, 1)) MB" -ForegroundColor DarkGray
    }
    
    if ($KeepLatest) {
        # Sort by version to keep the most recent
        $validDrivers = $uniqueDrivers | Where-Object { $_.Version -ne 'CORRUPTED/INACCESSIBLE' }
        $corruptedDrivers = $uniqueDrivers | Where-Object { $_.Version -eq 'CORRUPTED/INACCESSIBLE' }
        
        if ($validDrivers.Count -gt 1) {
            # Extract version numbers for sorting
            $sortedDrivers = $validDrivers | ForEach-Object {
                if ($_.Version -match 'ChromeDriver (\d+\.\d+\.\d+\.\d+)') {
                    $_ | Add-Member -NotePropertyName 'SortableVersion' -NotePropertyValue ([version]$matches[1]) -PassThru
                } else {
                    $_ | Add-Member -NotePropertyName 'SortableVersion' -NotePropertyValue ([version]'0.0.0.0') -PassThru
                }
            } | Sort-Object SortableVersion -Descending
            
            $latestDriver = $sortedDrivers[0]
            $oldDrivers = $sortedDrivers[1..($sortedDrivers.Count-1)]
            
            Write-Host "`n🎯 Latest version to keep:" -ForegroundColor Green
            Write-Host "  ✅ $($latestDriver.Path) - $($latestDriver.Version)" -ForegroundColor Green
            
            $driversToRemove = $oldDrivers + $corruptedDrivers
        } else {
            $driversToRemove = $corruptedDrivers
        }
    } else {
        # Propose to remove corrupted drivers
        $driversToRemove = $uniqueDrivers | Where-Object { $_.Version -eq 'CORRUPTED/INACCESSIBLE' }
    }
    
    if ($driversToRemove.Count -gt 0) {
        Write-Host "`n🗑️ ChromeDrivers to remove ($($driversToRemove.Count)):" -ForegroundColor Yellow
        
        foreach ($driver in $driversToRemove) {
            $reason = if ($driver.Version -eq 'CORRUPTED/INACCESSIBLE') { '(corrupted)' } else { '(outdated)' }
            Write-Host "  ❌ $($driver.Path) $reason" -ForegroundColor Red
        }
        
        if (-not $WhatIf) {
            $confirmation = Read-Host "`nConfirm deletion of these $($driversToRemove.Count) file(s)? (y/N)"
            if ($confirmation -match '^[yY]') {
                $removedCount = 0
                $errorCount = 0
                
                foreach ($driver in $driversToRemove) {
                    try {
                        Remove-Item -Path $driver.Path -Force
                        Write-Host "  ✅ Removed: $($driver.Path)" -ForegroundColor Green
                        $removedCount++
                    } catch {
                        Write-Host "  ❌ Error: $($driver.Path) - $($_.Exception.Message)" -ForegroundColor Red
                        $errorCount++
                    }
                }
                
                Write-Host "`n📊 Cleanup summary:" -ForegroundColor Cyan
                Write-Host "  Removed: $removedCount" -ForegroundColor Green
                Write-Host "  Errors: $errorCount" -ForegroundColor Red
                
                if ($removedCount -gt 0) {
                    Write-Host "💡 Restart PowerShell to refresh the PATH" -ForegroundColor Yellow
                }
            } else {
                Write-Host "❌ Deletion cancelled" -ForegroundColor Yellow
            }
        } else {
            Write-Host "`n💡 WhatIf mode: No deletion performed" -ForegroundColor Cyan
        }
    } else {
        Write-Host "`n✅ No cleanup needed" -ForegroundColor Green
    }
}
