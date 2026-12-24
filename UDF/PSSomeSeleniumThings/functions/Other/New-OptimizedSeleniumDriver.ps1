function New-OptimizedSeleniumDriver {
    <#
    .SYNOPSIS
        Creates a complete Selenium driver with optimized configuration and window management.

    .DESCRIPTION
        This function combines New-OptimizedChromeOptions, New-OptimizedChromeDriverService
        and window management into a single convenient function.

    .PARAMETER Url
        URL for app mode (minimal interface with title bar)

    .PARAMETER Headless
        Headless mode (no graphical interface)

    .PARAMETER ChromeDriverPath
        Path to the directory containing chromedriver.exe

    .PARAMETER WindowSize
        Window size (format: "width,height", default: "1200,800")

    .PARAMETER MaximizeWindow
        Maximize the window instead of using WindowSize

    .PARAMETER CenterWindow
        Center the window on the screen (default: true)

    .PARAMETER SuppressLogs
        Suppress all ChromeDriver logs (default: true)

    .OUTPUTS
        [OpenQA.Selenium.Chrome.ChromeDriver]

    .EXAMPLE
        $driver = New-OptimizedSeleniumDriver -Url "https://app.com"

    .EXAMPLE
        $driver = New-OptimizedSeleniumDriver -Headless -ChromeDriverPath "C:\ChromeDriver"

    .EXAMPLE
        $driver = New-OptimizedSeleniumDriver -MaximizeWindow -CenterWindow:$false

    .NOTES
        Author  : Loïc Ade
        Version : 1.0.0
    #>
    
    [CmdletBinding()]
    param(
        [Parameter(Mandatory=$false)]
        [string]$Url,
        
        [Parameter(Mandatory=$false)]
        [switch]$Headless,
        
        [Parameter(Mandatory=$false)]
        [string]$ChromeDriverPath,
        
        [Parameter(Mandatory=$false)]
        [string]$WindowSize = "1200,800",
        
        [Parameter(Mandatory=$false)]
        [switch]$MaximizeWindow,
        
        [Parameter(Mandatory=$false)]
        [switch]$CenterWindow = $true,
        
        [Parameter(Mandatory=$false)]
        [switch]$SuppressLogs = $true
    )
    
    try {
        # 1. Create Chrome options (without WindowSize which doesn't exist)
        $chromeOptions = New-OptimizedChromeOptions -Url $Url -Headless:$Headless -SuppressLogs:$SuppressLogs
        
        # 2. Create ChromeDriver service if path provided
        $driver = $null
        if ($ChromeDriverPath -and (Test-Path $ChromeDriverPath)) {
            # If it's an .exe file, use the parent directory
            if ($ChromeDriverPath.EndsWith('.exe')) {
                $chromeDriverService = New-OptimizedChromeDriverService -ChromeDriverPath (Split-Path $ChromeDriverPath) -SuppressLogs:$SuppressLogs
            } else {
                $chromeDriverService = New-OptimizedChromeDriverService -ChromeDriverPath $ChromeDriverPath -SuppressLogs:$SuppressLogs
            }
            $driver = New-Object OpenQA.Selenium.Chrome.ChromeDriver($chromeDriverService, $chromeOptions)
        } else {
            # Auto-detect ChromeDriver
            $possiblePaths = @(
                "${env:ProgramFiles}\ChromeDriver",
                "${env:USERPROFILE}\ChromeDriver"
            )
            
            $foundPath = $null
            foreach ($path in $possiblePaths) {
                $exePath = Join-Path $path "chromedriver.exe"
                if (Test-Path $exePath) {
                    $versionOutput = & $exePath --version 2>$null
                    if ($versionOutput -match 'ChromeDriver (\d+)\.') {
                        $majorVersion = [int]$matches[1]
                        if ($majorVersion -ge 100) {
                            $foundPath = $path
                            break
                        }
                    }
                }
            }
            
            if ($foundPath) {
                $chromeDriverService = New-OptimizedChromeDriverService -ChromeDriverPath $foundPath -SuppressLogs:$SuppressLogs
                $driver = New-Object OpenQA.Selenium.Chrome.ChromeDriver($chromeDriverService, $chromeOptions)
            } else {
                $driver = New-Object OpenQA.Selenium.Chrome.ChromeDriver($chromeOptions)
            }
        }
        
        # 3. Window configuration
        if (-not $Headless) {
            if ($MaximizeWindow) {
                # Maximize the window
                $driver.Manage().Window.Maximize()
            } else {
                # Use custom size and center if requested
                try {
                    # Parse the size
                    $sizeParts = $WindowSize -split ','
                    $windowWidth = [int]$sizeParts[0]
                    $windowHeight = [int]$sizeParts[1]
                    
                    if ($CenterWindow) {
                        # Get screen resolution for centering
                        Add-Type -AssemblyName System.Windows.Forms
                        $screen = [System.Windows.Forms.Screen]::PrimaryScreen.WorkingArea
                        
                        # Calculate position for centering
                        $centerX = [math]::Max(0, ($screen.Width - $windowWidth) / 2)
                        $centerY = [math]::Max(0, ($screen.Height - $windowHeight) / 2)
                        
                        # Apply size and centered position
                        $driver.Manage().Window.Size = New-Object System.Drawing.Size($windowWidth, $windowHeight)
                        $driver.Manage().Window.Position = New-Object System.Drawing.Point($centerX, $centerY)
                    } else {
                        # Default position (top-left corner)
                        $driver.Manage().Window.Size = New-Object System.Drawing.Size($windowWidth, $windowHeight)
                        $driver.Manage().Window.Position = New-Object System.Drawing.Point(100, 100)
                    }
                } catch {
                    # Fallback on error
                    $driver.Manage().Window.Size = New-Object System.Drawing.Size(1200, 800)
                    $driver.Manage().Window.Position = New-Object System.Drawing.Point(100, 100)
                }
            }
        }
        
        return $driver
        
    } catch {
        Write-Error "Error creating Selenium driver: $($_.Exception.Message)"
        return $null
    }
}
