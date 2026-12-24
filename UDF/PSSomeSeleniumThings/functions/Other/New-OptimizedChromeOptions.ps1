function New-OptimizedChromeOptions {
    <#
    .SYNOPSIS
        Creates optimized Chrome options for Selenium with minimal UI and suppressed logs.

    .DESCRIPTION
        This function generates a ChromeOptions object configured for:
        - Suppressing all logs and automation messages
        - Minimal interface (app mode or headless)
        - Complete hiding of automation indicators
        - Optimized performance

    .PARAMETER Url
        URL for app mode (minimal interface with title bar)

    .PARAMETER Headless
        Headless mode (no graphical interface)

    .PARAMETER Kiosk
        Fullscreen mode without any UI

    .PARAMETER SuppressLogs
        Suppresses all ChromeDriver logs (default: true)

    .PARAMETER WindowSize
        Custom window size (format: "1200,800")

    .OUTPUTS
        [OpenQA.Selenium.Chrome.ChromeOptions]

    .EXAMPLE
        $options = New-OptimizedChromeOptions -Url "https://app.com" -SuppressLogs
        $driver = New-Object OpenQA.Selenium.Chrome.ChromeDriver($options)

    .EXAMPLE
        $options = New-OptimizedChromeOptions -Headless -SuppressLogs
        $driver = New-Object OpenQA.Selenium.Chrome.ChromeDriver($options)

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
        [switch]$Kiosk,
        
        [Parameter(Mandatory=$false)]
        [switch]$SuppressLogs = $true,
        
        [Parameter(Mandatory=$false)]
        [string]$WindowSize = "1200,800"
    )
    
    $chromeOptions = New-Object OpenQA.Selenium.Chrome.ChromeOptions
    
    # Base arguments for security and performance
    $baseArguments = @(
        "--disable-web-security",
        "--no-sandbox",
        "--disable-dev-shm-usage",
        "--disable-blink-features=AutomationControlled",
        "--disable-infobars",
        "--disable-extensions",
        "--disable-plugins",
        "--disable-popup-blocking",
        "--disable-translate",
        "--disable-features=TranslateUI",
        "--disable-features=VizDisplayCompositor",
        "--disable-ipc-flooding-protection",
        "--no-first-run",
        "--no-default-browser-check",
        "--disable-default-apps",
        "--disable-component-extensions-with-background-pages",
        "--disable-background-timer-throttling",
        "--disable-renderer-backgrounding",
        "--disable-backgrounding-occluded-windows",
        "--disable-client-side-phishing-detection",
        "--disable-sync",
        "--metrics-recording-only",
        "--no-report-upload",
        "--disable-background-networking"
    )
    
    # Arguments to suppress logs if requested
    if ($SuppressLogs) {
        $logArguments = @(
            "--silent",
            "--log-level=3",
            "--disable-logging",
            "--disable-log-file",
            "--enable-logging=stderr",
            "--log-level=OFF"
        )
        $baseArguments += $logArguments
    }
    
    # Display mode
    if ($Kiosk) {
        $baseArguments += "--kiosk"
    } elseif ($Headless) {
        $baseArguments += "--headless"
    } elseif ($Url) {
        $baseArguments += "--app=$Url"
    } else {
        $baseArguments += "--window-size=$WindowSize"
    }
    
    # Add all arguments
    foreach ($arg in $baseArguments) {
        $chromeOptions.AddArgument($arg)
    }
    
    # Exclude automation arguments
    $chromeOptions.AddExcludedArgument("enable-automation")
    $chromeOptions.AddAdditionalCapability("useAutomationExtension", $false)
    
    # Preferences for a clean interface
    $prefs = @{
        "profile.default_content_setting_values.notifications" = 2
        "profile.default_content_settings.popups" = 0
        "profile.managed_default_content_settings.images" = 1
        "credentials_enable_service" = $false
        "profile.password_manager_enabled" = $false
        "profile.default_content_setting_values.geolocation" = 2
        "profile.default_content_setting_values.media_stream" = 2
        "autofill.profile_enabled" = $false
        "autofill.credit_card_enabled" = $false
        "translate.enabled" = $false
        "plugins.always_open_pdf_externally" = $true
    }
    
    foreach ($pref in $prefs.GetEnumerator()) {
        $chromeOptions.AddUserProfilePreference($pref.Key, $pref.Value)
    }
    
    return $chromeOptions
}