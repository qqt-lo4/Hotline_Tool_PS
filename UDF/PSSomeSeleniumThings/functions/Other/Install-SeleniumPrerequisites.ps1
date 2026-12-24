function Install-SeleniumPrerequisites {
    <#
    .SYNOPSIS
        Installs the prerequisites needed to use Selenium with PowerShell.

    .DESCRIPTION
        This function automatically installs:
        - The PowerShell Selenium module
        - Google Chrome (if not already installed)
        - ChromeDriver compatible with the installed Chrome version
        - Configures the PATH for ChromeDriver

    .PARAMETER InstallForAllUsers
        Switch to install components at the machine level rather than user level (requires admin rights)

    .PARAMETER Credential
        PSCredential object for authentication if needed (for enterprise environments)

    .PARAMETER ChromeDriverPath
        Custom path to install ChromeDriver (optional)

    .PARAMETER Force
        Forces reinstallation even if components are already present

    .PARAMETER SkipChrome
        Skips Chrome installation (if you only want Selenium + ChromeDriver)

    .EXAMPLE
        Install-SeleniumPrerequisites
        Basic installation at the user level

    .EXAMPLE
        Install-SeleniumPrerequisites -InstallForAllUsers
        Installation at the machine level (requires admin)

    .EXAMPLE
        Install-SeleniumPrerequisites -ChromeDriverPath "C:\Tools\ChromeDriver" -Force
        Installation with custom path and forces reinstallation

    .OUTPUTS
        Hashtable containing installation paths and statuses

    .NOTES
        Author  : Loïc Ade
        Version : 1.0.0
    #>
    
    [CmdletBinding()]
    param(
        [Parameter(Mandatory=$false)]
        [switch]$InstallForAllUsers,
        
        [Parameter(Mandatory=$false)]
        [PSCredential]$Credential,
        
        [Parameter(Mandatory=$false)]
        [string]$ChromeDriverPath,
        
        [Parameter(Mandatory=$false)]
        [switch]$Force,
        
        [Parameter(Mandatory=$false)]
        [switch]$SkipChrome
    )
    
    begin {
        Write-Host "🚀 Installing Selenium prerequisites..." -ForegroundColor Cyan

        # Check admin rights if needed
        if ($InstallForAllUsers) {
            $isAdmin = ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
            if (-not $isAdmin) {
                throw "Machine-level installation requires administrator rights. Restart PowerShell as administrator."
            }
            Write-Host "✓ Administrator rights confirmed" -ForegroundColor Green
        }
        
        $installationResult = @{
            'SeleniumModule' = @{ 'Installed' = $false; 'Path' = $null; 'Version' = $null }
            'Chrome' = @{ 'Installed' = $false; 'Path' = $null; 'Version' = $null }
            'ChromeDriver' = @{ 'Installed' = $false; 'Path' = $null; 'Version' = $null }
            'PathUpdated' = $false
            'InstallationScope' = if ($InstallForAllUsers) { 'AllUsers' } else { 'CurrentUser' }
            'TestPassed' = $false
        }
    }
    
    process {
        try {
            # 1. Install the Selenium PowerShell module
            Write-Host "📦 Installing Selenium PowerShell module..." -ForegroundColor Yellow
            
            $scope = if ($InstallForAllUsers) { "AllUsers" } else { "CurrentUser" }
            $existingModule = Get-Module -ListAvailable -Name Selenium | Select-Object -First 1
            
            if (-not $existingModule -or $Force) {
                $installParams = @{
                    Name = 'Selenium'
                    Force = $true
                    Scope = $scope
                    AllowClobber = $true
                }
                
                if ($Credential) {
                    $installParams.Credential = $Credential
                }
                
                try {
                    Install-Module @installParams
                    $installedModule = Get-Module -ListAvailable -Name Selenium | Select-Object -First 1
                    $installationResult.SeleniumModule.Installed = $true
                    $installationResult.SeleniumModule.Path = $installedModule.ModuleBase
                    $installationResult.SeleniumModule.Version = $installedModule.Version.ToString()
                    Write-Host "✅ Selenium module installed (v$($installedModule.Version))" -ForegroundColor Green
                } catch {
                    Write-Error "Error installing Selenium module: $($_.Exception.Message)"
                    throw
                }
            } else {
                $installationResult.SeleniumModule.Installed = $true
                $installationResult.SeleniumModule.Path = $existingModule.ModuleBase
                $installationResult.SeleniumModule.Version = $existingModule.Version.ToString()
                Write-Host "✅ Selenium module already installed (v$($existingModule.Version))" -ForegroundColor Green
            }
            
            # 2. Verify/Install Google Chrome
            if (-not $SkipChrome) {
                Write-Host "🌐 Checking for Google Chrome..." -ForegroundColor Yellow
                
                $chromePaths = @(
                    "${env:ProgramFiles}\Google\Chrome\Application\chrome.exe",
                    "${env:ProgramFiles(x86)}\Google\Chrome\Application\chrome.exe",
                    "${env:LOCALAPPDATA}\Google\Chrome\Application\chrome.exe"
                )
                
                $chromeFound = $false
                foreach ($path in $chromePaths) {
                    if (Test-Path $path) {
                        try {
                            $chromeVersion = (Get-ItemProperty $path).VersionInfo.ProductVersion
                            $installationResult.Chrome.Installed = $true
                            $installationResult.Chrome.Path = $path
                            $installationResult.Chrome.Version = $chromeVersion
                            Write-Host "✅ Chrome found: $path (v$chromeVersion)" -ForegroundColor Green
                            $chromeFound = $true
                            break
                        } catch {
                            continue
                        }
                    }
                }
                
                if (-not $chromeFound) {
                    Write-Host "⚠️ Google Chrome not found" -ForegroundColor Yellow
                    Write-Host "📥 Attempting automatic Chrome download..." -ForegroundColor Cyan
                    
                    try {
                        # Download Chrome installer
                        $chromeInstallerUrl = "https://dl.google.com/chrome/install/latest/chrome_installer.exe"
                        $installerPath = Join-Path $env:TEMP "chrome_installer.exe"
                        
                        Invoke-WebRequest -Uri $chromeInstallerUrl -OutFile $installerPath -UseBasicParsing
                        Write-Host "✓ Chrome installer downloaded" -ForegroundColor Green

                        # Install Chrome
                        $installArgs = if ($InstallForAllUsers) { "/S /system-level" } else { "/S" }
                        $process = Start-Process -FilePath $installerPath -ArgumentList $installArgs -Wait -PassThru
                        
                        if ($process.ExitCode -eq 0) {
                            Write-Host "✅ Chrome installed successfully" -ForegroundColor Green

                            # Verify the installation
                            Start-Sleep -Seconds 3
                            foreach ($path in $chromePaths) {
                                if (Test-Path $path) {
                                    $chromeVersion = (Get-ItemProperty $path).VersionInfo.ProductVersion
                                    $installationResult.Chrome.Installed = $true
                                    $installationResult.Chrome.Path = $path
                                    $installationResult.Chrome.Version = $chromeVersion
                                    break
                                }
                            }
                        } else {
                            Write-Warning "Chrome installation failed (Code: $($process.ExitCode))"
                        }
                        
                        # Clean up the installer
                        Remove-Item $installerPath -Force -ErrorAction SilentlyContinue
                        
                    } catch {
                        Write-Warning "Unable to install Chrome automatically: $($_.Exception.Message)"
                        Write-Host "Please install Chrome manually from: https://www.google.com/chrome/" -ForegroundColor Yellow
                    }
                }
            } else {
                Write-Host "⏭️ Chrome installation skipped (-SkipChrome)" -ForegroundColor Gray
            }
            
            # 3. Install ChromeDriver with advanced compatibility logic
            Write-Host "🔧 Installing ChromeDriver..." -ForegroundColor Yellow
            
            # Determine the installation directory
            if ($ChromeDriverPath) {
                $chromeDriverDir = $ChromeDriverPath
            } elseif ($InstallForAllUsers) {
                $chromeDriverDir = Join-Path $env:ProgramFiles "ChromeDriver"
            } else {
                $chromeDriverDir = Join-Path $env:USERPROFILE "ChromeDriver"
            }
            
            # Create directory if needed
            if (!(Test-Path $chromeDriverDir)) {
                New-Item -ItemType Directory -Path $chromeDriverDir -Force | Out-Null
                Write-Host "✓ ChromeDriver directory created: $chromeDriverDir" -ForegroundColor Green
            }
            
            $chromeDriverExePath = Join-Path $chromeDriverDir "chromedriver.exe"
            
            # Check if ChromeDriver already exists and its compatibility
            $needsInstallation = $true
            if ((Test-Path $chromeDriverExePath) -and -not $Force) {
                try {
                    # Check the existing ChromeDriver version
                    $currentDriverVersion = & $chromeDriverExePath --version 2>$null
                    if ($currentDriverVersion) {
                        Write-Host "✓ Existing ChromeDriver found: $currentDriverVersion" -ForegroundColor Gray
                        
                        # If Chrome is installed, check compatibility
                        if ($installationResult.Chrome.Installed) {
                            $chromeMajorVersion = $installationResult.Chrome.Version.Split('.')[0]
                            if ($currentDriverVersion -match 'ChromeDriver (\d+)\.') {
                                $driverMajorVersion = $matches[1]
                                if ($chromeMajorVersion -eq $driverMajorVersion) {
                                    Write-Host "✅ ChromeDriver compatible with Chrome v$($installationResult.Chrome.Version)" -ForegroundColor Green
                                    $needsInstallation = $false
                                    $installationResult.ChromeDriver.Installed = $true
                                    $installationResult.ChromeDriver.Path = $chromeDriverExePath
                                    $installationResult.ChromeDriver.Version = $currentDriverVersion
                                } else {
                                    Write-Host "⚠️ Incompatibility: Chrome v$chromeMajorVersion vs ChromeDriver v$driverMajorVersion" -ForegroundColor Yellow
                                }
                            }
                        } else {
                            # No Chrome installed, keep existing driver
                            $needsInstallation = $false
                            $installationResult.ChromeDriver.Installed = $true
                            $installationResult.ChromeDriver.Path = $chromeDriverExePath
                            $installationResult.ChromeDriver.Version = $currentDriverVersion
                        }
                    }
                } catch {
                    Write-Host "⚠️ Unable to check existing ChromeDriver version" -ForegroundColor Yellow
                }
            }
            
            if ($needsInstallation) {
                try {
                    # Determine which ChromeDriver version to download with advanced logic
                    $chromeDriverVersion = $null
                    $downloadUrl = $null
                    
                    if ($installationResult.Chrome.Installed) {
                        $chromeMajorVersion = $installationResult.Chrome.Version.Split('.')[0]
                        Write-Host "✓ Chrome major version detected: $chromeMajorVersion" -ForegroundColor Green
                        
                        # Try the old Google API first (for versions < 115)
                        try {
                            $chromeDriverVersion = Invoke-RestMethod -Uri "https://chromedriver.storage.googleapis.com/LATEST_RELEASE_$chromeMajorVersion" -ErrorAction Stop
                            $downloadUrl = "https://chromedriver.storage.googleapis.com/$chromeDriverVersion/chromedriver_win32.zip"
                            Write-Host "✓ Compatible ChromeDriver version found (legacy API): $chromeDriverVersion" -ForegroundColor Green
                        } catch {
                            # For Chrome 115+, use the new Chrome for Testing API
                            try {
                                Write-Host "⚠️ Legacy API unavailable, trying Chrome for Testing API..." -ForegroundColor Yellow
                                $chromeForTestingUrl = "https://googlechromelabs.github.io/chrome-for-testing/known-good-versions-with-downloads.json"
                                $chromeForTestingData = Invoke-RestMethod -Uri $chromeForTestingUrl -ErrorAction Stop
                                
                                # Find the ChromeDriver version compatible with Chrome
                                $compatibleVersion = $chromeForTestingData.versions | 
                                    Where-Object { $_.version.StartsWith("$chromeMajorVersion.") -and $_.downloads.chromedriver } |
                                    Sort-Object { [version]$_.version } |
                                    Select-Object -Last 1
                                
                                if ($compatibleVersion) {
                                    $chromeDriverVersion = $compatibleVersion.version
                                    $downloadUrl = ($compatibleVersion.downloads.chromedriver | Where-Object { $_.platform -eq "win32" }).url
                                    Write-Host "✓ Compatible ChromeDriver version found (Chrome for Testing): $chromeDriverVersion" -ForegroundColor Green
                                } else {
                                    throw "No compatible version found for Chrome $chromeMajorVersion"
                                }
                            } catch {
                                # Last attempt: use the latest stable version
                                Write-Host "⚠️ Chrome for Testing API failed, using latest stable version..." -ForegroundColor Yellow
                                try {
                                    $chromeDriverVersion = Invoke-RestMethod -Uri "https://chromedriver.storage.googleapis.com/LATEST_RELEASE" -ErrorAction Stop
                                    $downloadUrl = "https://chromedriver.storage.googleapis.com/$chromeDriverVersion/chromedriver_win32.zip"
                                    Write-Host "⚠️ Using latest ChromeDriver version: $chromeDriverVersion" -ForegroundColor Yellow
                                    Write-Host "   ⚠️ This version may not be compatible with Chrome $chromeMajorVersion" -ForegroundColor Yellow
                                } catch {
                                    throw "Unable to determine a compatible ChromeDriver version"
                                }
                            }
                        }
                    } else {
                        # No Chrome, use the latest version
                        try {
                            $chromeDriverVersion = Invoke-RestMethod -Uri "https://chromedriver.storage.googleapis.com/LATEST_RELEASE" -ErrorAction Stop
                            $downloadUrl = "https://chromedriver.storage.googleapis.com/$chromeDriverVersion/chromedriver_win32.zip"
                            Write-Host "✓ Latest ChromeDriver version: $chromeDriverVersion" -ForegroundColor Green
                        } catch {
                            throw "Unable to download the latest ChromeDriver version"
                        }
                    }
                    
                    # Download ChromeDriver with handling of new archive structures
                    $zipPath = Join-Path $chromeDriverDir "chromedriver.zip"
                    
                    Write-Host "📥 Downloading ChromeDriver v$chromeDriverVersion..." -ForegroundColor Cyan
                    Write-Host "   URL: $downloadUrl" -ForegroundColor Gray
                    
                    try {
                        Invoke-WebRequest -Uri $downloadUrl -OutFile $zipPath -UseBasicParsing
                    } catch {
                        # If the Chrome for Testing URL fails, try the old API
                        if ($downloadUrl -match "googlechromelabs" -or $downloadUrl -match "chrome-for-testing") {
                            Write-Host "⚠️ Chrome for Testing download failed, trying legacy API..." -ForegroundColor Yellow
                            $downloadUrl = "https://chromedriver.storage.googleapis.com/$chromeDriverVersion/chromedriver_win32.zip"
                            Invoke-WebRequest -Uri $downloadUrl -OutFile $zipPath -UseBasicParsing
                        } else {
                            throw
                        }
                    }
                    
                    # Smart extraction with subfolder handling
                    Add-Type -AssemblyName System.IO.Compression.FileSystem
                    
                    # Remove old file if it exists
                    if (Test-Path $chromeDriverExePath) {
                        Remove-Item $chromeDriverExePath -Force
                    }
                    
                    # Create a temporary folder for extraction
                    $tempExtractDir = Join-Path $chromeDriverDir "temp_extract"
                    if (Test-Path $tempExtractDir) {
                        Remove-Item $tempExtractDir -Recurse -Force
                    }
                    New-Item -ItemType Directory -Path $tempExtractDir -Force | Out-Null
                    
                    # Extract to temporary folder
                    [System.IO.Compression.ZipFile]::ExtractToDirectory($zipPath, $tempExtractDir)
                    Remove-Item $zipPath -Force
                    
                    # Search for chromedriver.exe in all subfolders
                    $foundDriverPath = Get-ChildItem -Path $tempExtractDir -Filter "chromedriver.exe" -Recurse | Select-Object -First 1
                    
                    if ($foundDriverPath) {
                        # Copy to final directory
                        Copy-Item -Path $foundDriverPath.FullName -Destination $chromeDriverExePath -Force
                        Write-Host "✓ ChromeDriver extracted from: $($foundDriverPath.FullName)" -ForegroundColor Green
                        
                        # Clean up temporary folder
                        Remove-Item $tempExtractDir -Recurse -Force
                    } else {
                        # Diagnostic if not found
                        Write-Host "🔍 Archive contents:" -ForegroundColor Yellow
                        Get-ChildItem -Path $tempExtractDir -Recurse | ForEach-Object {
                            Write-Host "   $($_.FullName)" -ForegroundColor Gray
                        }
                        Remove-Item $tempExtractDir -Recurse -Force
                        throw "chromedriver.exe file not found in the archive"
                    }
                    
                    # Verify final installation
                    if (Test-Path $chromeDriverExePath) {
                        $driverVersion = & $chromeDriverExePath --version 2>$null
                        $installationResult.ChromeDriver.Installed = $true
                        $installationResult.ChromeDriver.Path = $chromeDriverExePath
                        $installationResult.ChromeDriver.Version = $driverVersion
                        Write-Host "✅ ChromeDriver installed: $chromeDriverExePath" -ForegroundColor Green
                        Write-Host "   Version: $driverVersion" -ForegroundColor Gray
                    } else {
                        throw "ChromeDriver not accessible after extraction and copy"
                    }
                    
                } catch {
                    Write-Error "Error installing ChromeDriver: $($_.Exception.Message)"
                    Write-Host "Download manually from: https://chromedriver.chromium.org/" -ForegroundColor Yellow
                }
            }
            
            # 4. Update PATH with priority
            if ($installationResult.ChromeDriver.Installed) {
                Write-Host "🔧 Configuring PATH..." -ForegroundColor Yellow
                
                $pathScope = if ($InstallForAllUsers) { "Machine" } else { "User" }
                $currentPath = [Environment]::GetEnvironmentVariable("PATH", $pathScope)
                
                # Ensure ChromeDriver directory is FIRST in the PATH
                $pathEntries = $currentPath -split ';' | Where-Object { $_ -and $_ -ne $chromeDriverDir }
                $newPath = @($chromeDriverDir) + $pathEntries -join ';'
                
                try {
                    [Environment]::SetEnvironmentVariable("PATH", $newPath, $pathScope)

                    # Force PATH update in current session
                    $env:PATH = $newPath
                    
                    $installationResult.PathUpdated = $true
                    Write-Host "✅ PATH updated with priority ($pathScope)" -ForegroundColor Green
                    
                    # Verify that the correct ChromeDriver is now accessible
                    try {
                        $pathDriverVersion = & chromedriver --version 2>$null
                        Write-Host "✓ ChromeDriver in PATH: $($pathDriverVersion.Trim())" -ForegroundColor Green
                    } catch {
                        Write-Host "⚠️ ChromeDriver not accessible via PATH: $($_.Exception.Message)" -ForegroundColor Yellow
                    }
                    
                } catch {
                    Write-Warning "Unable to update PATH: $($_.Exception.Message)"
                    $installationResult.PathUpdated = $false
                }
            }
            
            # 5. Final test with improved diagnostic and explicit path
            Write-Host "🧪 Testing installation..." -ForegroundColor Yellow
            try {
                Import-Module Selenium -Force
                
                $chromeOptions = New-Object OpenQA.Selenium.Chrome.ChromeOptions
                $chromeOptions.AddArgument("--headless")
                $chromeOptions.AddArgument("--no-sandbox")
                $chromeOptions.AddArgument("--disable-dev-shm-usage")
                $chromeOptions.AddArgument("--disable-gpu")
                
                # Explicitly add the path to Chrome if available
                if ($installationResult.Chrome.Installed) {
                    $chromeOptions.BinaryLocation = $installationResult.Chrome.Path
                    Write-Host "✓ Chrome path configured: $($installationResult.Chrome.Path)" -ForegroundColor Green
                }
                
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
                
                Write-Host "🌐 Navigating to test page..." -ForegroundColor Cyan
                $driver.Navigate().GoToUrl("about:blank")
                $title = $driver.Title
                
                Write-Host "🔍 Verifying navigation..." -ForegroundColor Cyan
                $url = $driver.Url
                
                $driver.Quit()
                
                Write-Host "✅ Test passed! Selenium is operational" -ForegroundColor Green
                Write-Host "   Page title: '$title'" -ForegroundColor Gray
                Write-Host "   Final URL: $url" -ForegroundColor Gray
                $installationResult.TestPassed = $true
                
            } catch {
                Write-Host "❌ Test failed: $($_.Exception.Message)" -ForegroundColor Red
                
                # Detailed diagnostic in case of error
                if ($_.Exception.Message -match "cannot find Chrome binary") {
                    Write-Host "🔍 Diagnostic: Chrome not found by ChromeDriver" -ForegroundColor Yellow
                    Write-Host "   Chrome installed: $($installationResult.Chrome.Installed)" -ForegroundColor Gray
                    if ($installationResult.Chrome.Installed) {
                        Write-Host "   Chrome path: $($installationResult.Chrome.Path)" -ForegroundColor Gray
                        Write-Host "   File exists: $(Test-Path $installationResult.Chrome.Path)" -ForegroundColor Gray
                    }
                    Write-Host "   Chrome version: $($installationResult.Chrome.Version)" -ForegroundColor Gray
                    Write-Host "   ChromeDriver version: $($installationResult.ChromeDriver.Version)" -ForegroundColor Gray

                    # Suggest a solution
                    Write-Host "💡 Possible solutions:" -ForegroundColor Cyan
                    Write-Host "   1. Restart PowerShell to refresh environment variables" -ForegroundColor Yellow
                    Write-Host "   2. Reinstall with: Install-SeleniumPrerequisites -Force" -ForegroundColor Yellow
                    Write-Host "   3. Check version compatibility" -ForegroundColor Yellow
                } elseif ($_.Exception.Message -match "version") {
                    Write-Host "🔍 Diagnostic: Version compatibility issue" -ForegroundColor Yellow
                    Write-Host "💡 Solution: Run Install-SeleniumPrerequisites -Force to update ChromeDriver" -ForegroundColor Yellow
                } elseif ($_.Exception.Message -match "session not created") {
                    Write-Host "🔍 Diagnostic: Version incompatibility detected" -ForegroundColor Yellow
                    
                    # Check which ChromeDriver is being used
                    try {
                        $whichDriver = Get-Command chromedriver -ErrorAction SilentlyContinue
                        if ($whichDriver) {
                            Write-Host "   ChromeDriver in PATH: $($whichDriver.Source)" -ForegroundColor Gray
                            $pathDriverVersion = & $whichDriver.Source --version 2>$null
                            Write-Host "   PATH version: $pathDriverVersion" -ForegroundColor Gray
                        }
                    } catch {}
                    
                    # Check the installed driver
                    $installedDriverPath = Join-Path $chromeDriverDir "chromedriver.exe"
                    if (Test-Path $installedDriverPath) {
                        $installedVersion = & $installedDriverPath --version 2>$null
                        Write-Host "   Installed driver: $installedDriverPath" -ForegroundColor Gray
                        Write-Host "   Installed version: $installedVersion" -ForegroundColor Gray
                    }
                    
                    Write-Host "💡 Solution: Restart PowerShell or use Repair-ChromeDriverCompatibility" -ForegroundColor Yellow
                }
                
                $installationResult.TestPassed = $false
                $installationResult.TestError = $_.Exception.Message
            }
            
        } catch {
            Write-Error "General installation error: $($_.Exception.Message)"
            throw
        }
    }
    
    end {
        # Installation summary
        Write-Host "`n📋 Installation summary:" -ForegroundColor Cyan
        Write-Host "  Scope: $($installationResult.InstallationScope)" -ForegroundColor Gray
        Write-Host "  Module Selenium: $(if($installationResult.SeleniumModule.Installed){'✅'}else{'❌'}) $($installationResult.SeleniumModule.Version)" -ForegroundColor Gray
        Write-Host "  Chrome: $(if($installationResult.Chrome.Installed){'✅'}else{'❌'}) $($installationResult.Chrome.Version)" -ForegroundColor Gray
        Write-Host "  ChromeDriver: $(if($installationResult.ChromeDriver.Installed){'✅'}else{'❌'}) $($installationResult.ChromeDriver.Version)" -ForegroundColor Gray
        Write-Host "  PATH updated: $(if($installationResult.PathUpdated){'✅'}else{'❌'})" -ForegroundColor Gray
        Write-Host "  Final test: $(if($installationResult.TestPassed){'✅'}else{'❌'})" -ForegroundColor Gray
        
        if (-not $installationResult.TestPassed -and $installationResult.TestError) {
            Write-Host "`n💡 Note:" -ForegroundColor Cyan
            Write-Host "  If the test fails but components are installed," -ForegroundColor Yellow
            Write-Host "  restart PowerShell or use Repair-ChromeDriverCompatibility" -ForegroundColor Yellow
        }
        
        return $installationResult
    }
}
