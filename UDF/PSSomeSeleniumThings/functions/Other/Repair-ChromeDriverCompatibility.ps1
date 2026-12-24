function Repair-ChromeDriverCompatibility {
    <#
    .SYNOPSIS
        Detects and fixes Chrome/ChromeDriver version incompatibilities.

    .DESCRIPTION
        This function automatically detects and fixes version incompatibilities
        between Chrome and ChromeDriver by downloading the appropriate ChromeDriver version.
        It checks the Chrome version, finds the ChromeDriver, compares their major versions,
        downloads a compatible version from Google APIs (both old and Chrome for Testing),
        updates the PATH, and runs a functional test.

    .PARAMETER InstallForAllUsers
        Switch to install ChromeDriver at machine level rather than user level (requires admin)

    .PARAMETER Force
        Forces download even if versions appear compatible

    .OUTPUTS
        [Hashtable] containing repair details including ChromeDetected, ChromeDriverDetected,
        CompatibilityIssue, RepairAttempted, RepairSuccessful, version information, and errors

    .EXAMPLE
        Repair-ChromeDriverCompatibility
        # Automatic compatibility fix

    .EXAMPLE
        Repair-ChromeDriverCompatibility -InstallForAllUsers -Force
        # Force machine-level fix

    .NOTES
        Author  : Loïc Ade
        Version : 1.0.0
    #>
    
    [CmdletBinding()]
    param(
        [Parameter(Mandatory=$false)]
        [switch]$InstallForAllUsers,
        
        [Parameter(Mandatory=$false)]
        [switch]$Force
    )
    
    begin {
        Write-Host "🔧 ChromeDriver compatibility diagnostics and repair..." -ForegroundColor Cyan
        
        $repairResult = @{
            'ChromeDetected' = $false
            'ChromeDriverDetected' = $false
            'CompatibilityIssue' = $false
            'RepairAttempted' = $false
            'RepairSuccessful' = $false
            'ChromeVersion' = $null
            'OldDriverVersion' = $null
            'NewDriverVersion' = $null
            'Error' = $null
        }
    }
    
    process {
        try {
            # 1. Detect Chrome
            Write-Host "🌐 Detecting Chrome..." -ForegroundColor Yellow
            $chromePaths = @(
                "${env:ProgramFiles}\Google\Chrome\Application\chrome.exe",
                "${env:ProgramFiles(x86)}\Google\Chrome\Application\chrome.exe",
                "${env:LOCALAPPDATA}\Google\Chrome\Application\chrome.exe"
            )
            
            $chromeFound = $false
            $chromeVersion = $null
            $chromePath = $null
            
            foreach ($path in $chromePaths) {
                if (Test-Path $path) {
                    try {
                        $chromeVersion = (Get-ItemProperty $path).VersionInfo.ProductVersion
                        $chromePath = $path
                        $chromeFound = $true
                        $repairResult.ChromeDetected = $true
                        $repairResult.ChromeVersion = $chromeVersion
                        Write-Host "✓ Chrome found: v$chromeVersion" -ForegroundColor Green
                        break
                    } catch {
                        continue
                    }
                }
            }
            
            if (-not $chromeFound) {
                throw "Google Chrome not found. Install Chrome first."
            }
            
            # 2. Detect ChromeDriver
            Write-Host "🔧 Detecting ChromeDriver..." -ForegroundColor Yellow
            $chromeDriverPath = $null
            $currentDriverVersion = $null
            
            # Search for ChromeDriver
            $chromeDriverPaths = @(
                "${env:ProgramFiles}\ChromeDriver\chromedriver.exe",
                "${env:USERPROFILE}\ChromeDriver\chromedriver.exe"
            )
            
            # Add from PATH
            try {
                $chromeDriverInPath = Get-Command chromedriver -ErrorAction SilentlyContinue
                if ($chromeDriverInPath) {
                    $chromeDriverPaths = @($chromeDriverInPath.Source) + $chromeDriverPaths
                }
            } catch {}
            
            foreach ($path in $chromeDriverPaths) {
                if (Test-Path $path) {
                    try {
                        $currentDriverVersion = & $path --version 2>$null
                        if ($currentDriverVersion) {
                            $chromeDriverPath = $path
                            $repairResult.ChromeDriverDetected = $true
                            $repairResult.OldDriverVersion = $currentDriverVersion.Trim()
                            Write-Host "✓ ChromeDriver found: $($currentDriverVersion.Trim())" -ForegroundColor Green
                            break
                        }
                    } catch {
                        continue
                    }
                }
            }
            
            # 3. Check compatibility
            Write-Host "🔄 Checking compatibility..." -ForegroundColor Yellow
            $chromeMajorVersion = $chromeVersion.Split('.')[0]
            $needsUpdate = $Force
            
            if ($currentDriverVersion) {
                if ($currentDriverVersion -match 'ChromeDriver (\d+)\.') {
                    $driverMajorVersion = $matches[1]
                    if ($chromeMajorVersion -ne $driverMajorVersion) {
                        $needsUpdate = $true
                        $repairResult.CompatibilityIssue = $true
                        Write-Host "❌ Incompatibility detected: Chrome v$chromeMajorVersion vs ChromeDriver v$driverMajorVersion" -ForegroundColor Red
                    } else {
                        Write-Host "✅ Compatible versions: Chrome v$chromeMajorVersion = ChromeDriver v$driverMajorVersion" -ForegroundColor Green
                    }
                } else {
                    $needsUpdate = $true
                    Write-Host "⚠️ Unable to determine ChromeDriver version" -ForegroundColor Yellow
                }
            } else {
                $needsUpdate = $true
                Write-Host "❌ ChromeDriver not found or not functional" -ForegroundColor Red
            }
            
            # 4. Download compatible version if needed
            if ($needsUpdate) {
                Write-Host "🔄 Downloading compatible version..." -ForegroundColor Cyan
                $repairResult.RepairAttempted = $true
                
                # Determine installation directory
                $chromeDriverDir = if ($InstallForAllUsers) {
                    Join-Path $env:ProgramFiles "ChromeDriver"
                } elseif ($chromeDriverPath) {
                    Split-Path $chromeDriverPath
                } else {
                    Join-Path $env:USERPROFILE "ChromeDriver"
                }
                
                # Create directory if needed
                if (!(Test-Path $chromeDriverDir)) {
                    New-Item -ItemType Directory -Path $chromeDriverDir -Force | Out-Null
                }
                
                # Determine version to download
                $chromeDriverVersion = $null
                $downloadUrl = $null
                
                try {
                    # Try old Google API first
                    try {
                        $chromeDriverVersion = Invoke-RestMethod -Uri "https://chromedriver.storage.googleapis.com/LATEST_RELEASE_$chromeMajorVersion" -ErrorAction Stop
                        $downloadUrl = "https://chromedriver.storage.googleapis.com/$chromeDriverVersion/chromedriver_win32.zip"
                        Write-Host "✓ Compatible version found (Google API): $chromeDriverVersion" -ForegroundColor Green
                    } catch {
                        # For Chrome 115+, use Chrome for Testing
                        Write-Host "ℹ️ Trying Chrome for Testing API..." -ForegroundColor Cyan
                        $chromeForTestingUrl = "https://googlechromelabs.github.io/chrome-for-testing/known-good-versions-with-downloads.json"
                        $chromeForTestingData = Invoke-RestMethod -Uri $chromeForTestingUrl -ErrorAction Stop
                        
                        $compatibleVersion = $chromeForTestingData.versions | 
                            Where-Object { $_.version.StartsWith("$chromeMajorVersion.") -and $_.downloads.chromedriver } |
                            Sort-Object { [version]$_.version } |
                            Select-Object -Last 1
                        
                        if ($compatibleVersion) {
                            $chromeDriverVersion = $compatibleVersion.version
                            $downloadUrl = ($compatibleVersion.downloads.chromedriver | Where-Object { $_.platform -eq "win32" }).url
                            Write-Host "✓ Compatible version found (Chrome for Testing): $chromeDriverVersion" -ForegroundColor Green
                        } else {
                            throw "No compatible version found"
                        }
                    }
                    
                    # Download and install
                    $zipPath = Join-Path $chromeDriverDir "chromedriver.zip"
                    Write-Host "📥 Downloading: $downloadUrl" -ForegroundColor Cyan
                    
                    Invoke-WebRequest -Uri $downloadUrl -OutFile $zipPath -UseBasicParsing
                    
                    # Remove old driver
                    $chromeDriverExePath = Join-Path $chromeDriverDir "chromedriver.exe"
                    if (Test-Path $chromeDriverExePath) {
                        Remove-Item $chromeDriverExePath -Force
                    }
                    
                    # Create temp folder for extraction
                    $tempExtractDir = Join-Path $chromeDriverDir "temp_extract"
                    if (Test-Path $tempExtractDir) {
                        Remove-Item $tempExtractDir -Recurse -Force
                    }
                    New-Item -ItemType Directory -Path $tempExtractDir -Force | Out-Null
                    
                    # Extract to temp folder
                    Add-Type -AssemblyName System.IO.Compression.FileSystem
                    [System.IO.Compression.ZipFile]::ExtractToDirectory($zipPath, $tempExtractDir)
                    Remove-Item $zipPath -Force
                    
                    # Search for chromedriver.exe in all subfolders
                    $chromeDriverFiles = Get-ChildItem -Path $tempExtractDir -Name "chromedriver.exe" -Recurse
                    
                    if ($chromeDriverFiles.Count -gt 0) {
                        # Take the first chromedriver.exe found
                        $sourceDriverPath = Join-Path $tempExtractDir $chromeDriverFiles[0]

                        # If the file is in a subfolder, get the full path
                        $foundDriverFile = Get-ChildItem -Path $tempExtractDir -Name "chromedriver.exe" -Recurse | Select-Object -First 1
                        $foundDriverPath = Get-ChildItem -Path $tempExtractDir -Filter "chromedriver.exe" -Recurse | Select-Object -First 1
                        
                        if ($foundDriverPath) {
                            # Copy to final directory
                            Copy-Item -Path $foundDriverPath.FullName -Destination $chromeDriverExePath -Force
                            Write-Host "✓ ChromeDriver extracted from: $($foundDriverPath.FullName)" -ForegroundColor Green
                        } else {
                            throw "chromedriver.exe file not found in archive"
                        }
                    } else {
                        # List content for diagnostics
                        Write-Host "🔍 Archive content:" -ForegroundColor Yellow
                        Get-ChildItem -Path $tempExtractDir -Recurse | ForEach-Object {
                            Write-Host "   $($_.FullName)" -ForegroundColor Gray
                        }
                        throw "No chromedriver.exe file found in archive"
                    }
                    
                    # Clean up temp folder
                    Remove-Item $tempExtractDir -Recurse -Force
                    
                    # Verify final installation
                    if (Test-Path $chromeDriverExePath) {
                        $newDriverVersion = & $chromeDriverExePath --version 2>$null
                        $repairResult.NewDriverVersion = $newDriverVersion.Trim()
                        $repairResult.RepairSuccessful = $true
                        Write-Host "✅ ChromeDriver updated: $($newDriverVersion.Trim())" -ForegroundColor Green
                    } else {
                        throw "ChromeDriver not accessible after extraction and copy"
                    }
                    
                } catch {
                    $repairResult.Error = $_.Exception.Message
                    throw "Error during download: $($_.Exception.Message)"
                }
                
                # 5. Update PATH and force reload
                if ($repairResult.RepairSuccessful) {
                    Write-Host "🔧 Configuring PATH and reloading..." -ForegroundColor Yellow
                    
                    $pathScope = if ($InstallForAllUsers) { "Machine" } else { "User" }
                    $currentPath = [Environment]::GetEnvironmentVariable("PATH", $pathScope)
                    
                    # Ensure ChromeDriver directory is FIRST in PATH
                    $pathEntries = $currentPath -split ';' | Where-Object { $_ -and $_ -ne $chromeDriverDir }
                    $newPath = @($chromeDriverDir) + $pathEntries -join ';'
                    
                    try {
                        [Environment]::SetEnvironmentVariable("PATH", $newPath, $pathScope)
                        
                        # Force PATH update in current session
                        $env:PATH = $newPath

                        Write-Host "✅ PATH updated with priority for: $chromeDriverDir" -ForegroundColor Green

                        # Verify that the correct ChromeDriver is now accessible
                        try {
                            $pathDriverVersion = & chromedriver --version 2>$null
                            Write-Host "✓ ChromeDriver in PATH: $($pathDriverVersion.Trim())" -ForegroundColor Green
                        } catch {
                            Write-Host "⚠️ ChromeDriver not accessible via PATH: $($_.Exception.Message)" -ForegroundColor Yellow
                        }
                        
                    } catch {
                        Write-Host "⚠️ Unable to update PATH: $($_.Exception.Message)" -ForegroundColor Yellow
                    }
                }
                
            } else {
                Write-Host "✅ No update needed" -ForegroundColor Green
            }
            
            # 6. Final test with explicit path
            if ($repairResult.RepairSuccessful -or (-not $needsUpdate)) {
                Write-Host "🧪 Testing functionality..." -ForegroundColor Yellow
                try {
                    Import-Module Selenium -Force
                    
                    $chromeOptions = New-Object OpenQA.Selenium.Chrome.ChromeOptions
                    $chromeOptions.AddArgument("--headless")
                    $chromeOptions.AddArgument("--no-sandbox")
                    $chromeOptions.AddArgument("--disable-dev-shm-usage")
                    $chromeOptions.BinaryLocation = $chromePath
                    
                    # Explicitly use the new ChromeDriver
                    $finalChromeDriverPath = Join-Path $chromeDriverDir "chromedriver.exe"
                    if (Test-Path $finalChromeDriverPath) {
                        $driverService = [OpenQA.Selenium.Chrome.ChromeDriverService]::CreateDefaultService($chromeDriverDir)
                        $driver = New-Object OpenQA.Selenium.Chrome.ChromeDriver($driverService, $chromeOptions)
                        Write-Host "✓ Using ChromeDriver: $finalChromeDriverPath" -ForegroundColor Green
                    } else {
                        # Fallback to default driver
                        $driver = New-Object OpenQA.Selenium.Chrome.ChromeDriver($chromeOptions)
                        Write-Host "⚠️ Using default ChromeDriver (PATH)" -ForegroundColor Yellow
                    }
                    
                    $driver.Navigate().GoToUrl("about:blank")
                    $title = $driver.Title
                    $driver.Quit()
                    
                    Write-Host "✅ Compatibility test successful!" -ForegroundColor Green
                    Write-Host "   Page title: '$title'" -ForegroundColor Gray
                    $repairResult.TestPassed = $true
                    
                } catch {
                    Write-Host "❌ Test failed: $($_.Exception.Message)" -ForegroundColor Red

                    # Detailed diagnostics
                    Write-Host "🔍 Detailed diagnostics:" -ForegroundColor Yellow

                    # Check which ChromeDriver is being used
                    try {
                        $whichDriver = Get-Command chromedriver -ErrorAction SilentlyContinue
                        if ($whichDriver) {
                            Write-Host "   ChromeDriver in PATH: $($whichDriver.Source)" -ForegroundColor Gray
                            $pathDriverVersion = & $whichDriver.Source --version 2>$null
                            Write-Host "   PATH version: $pathDriverVersion" -ForegroundColor Gray
                        }
                    } catch {}

                    # Check installed driver
                    $installedDriverPath = Join-Path $chromeDriverDir "chromedriver.exe"
                    if (Test-Path $installedDriverPath) {
                        $installedVersion = & $installedDriverPath --version 2>$null
                        Write-Host "   Installed driver: $installedDriverPath" -ForegroundColor Gray
                        Write-Host "   Installed version: $installedVersion" -ForegroundColor Gray
                    }

                    # Suggestions
                    Write-Host "💡 Suggestions:" -ForegroundColor Cyan
                    Write-Host "   1. Restart PowerShell to refresh PATH" -ForegroundColor Yellow
                    Write-Host "   2. Or use explicit path in your Selenium code" -ForegroundColor Yellow
                    
                    $repairResult.TestPassed = $false
                    $repairResult.TestError = $_.Exception.Message
                }
            }
            
        } catch {
            $repairResult.Error = $_.Exception.Message
            Write-Host "❌ Error during repair: $($_.Exception.Message)" -ForegroundColor Red
        }
    }
    
    end {
        # Summary
        Write-Host "`n📋 Repair summary:" -ForegroundColor Cyan
        Write-Host "  Chrome detected: $(if($repairResult.ChromeDetected){'✅'}else{'❌'}) $($repairResult.ChromeVersion)" -ForegroundColor Gray
        Write-Host "  ChromeDriver detected: $(if($repairResult.ChromeDriverDetected){'✅'}else{'❌'})" -ForegroundColor Gray
        Write-Host "  Compatibility issue: $(if($repairResult.CompatibilityIssue){'✅ Fixed'}elseif($Force){'✅ Forced'}else{'❌ None'})" -ForegroundColor Gray
        Write-Host "  Repair attempted: $(if($repairResult.RepairAttempted){'✅'}else{'❌'})" -ForegroundColor Gray
        Write-Host "  Repair successful: $(if($repairResult.RepairSuccessful){'✅'}else{'❌'})" -ForegroundColor Gray
        if ($null -ne $repairResult.TestPassed) {
            Write-Host "  Final test: $(if($repairResult.TestPassed){'✅'}else{'❌'})" -ForegroundColor Gray
        }

        if ($repairResult.Error) {
            Write-Host "  Error: $($repairResult.Error)" -ForegroundColor Red
        }
        
        return $repairResult
    }
}
