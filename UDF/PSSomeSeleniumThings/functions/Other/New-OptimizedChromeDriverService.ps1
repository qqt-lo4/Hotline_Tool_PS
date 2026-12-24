function New-OptimizedChromeDriverService {
    <#
    .SYNOPSIS
        Creates an optimized ChromeDriver service with suppressed logs

    .DESCRIPTION
        Creates a ChromeDriverService configured to suppress all logs and
        diagnostic messages for a cleaner output.

    .PARAMETER ChromeDriverPath
        Path to the directory containing chromedriver.exe.

    .PARAMETER SuppressLogs
        Suppress all service logs (default: true).

    .OUTPUTS
        [OpenQA.Selenium.Chrome.ChromeDriverService]. Configured ChromeDriver service.

    .EXAMPLE
        $service = New-OptimizedChromeDriverService -ChromeDriverPath "C:\ChromeDriver" -SuppressLogs
        $driver = New-Object OpenQA.Selenium.Chrome.ChromeDriver($service, $options)

    .NOTES
        Author  : Loïc Ade
        Version : 1.0.0
    #>
    
    [CmdletBinding()]
    param(
        [Parameter(Mandatory=$true)]
        [string]$ChromeDriverPath,
        
        [Parameter(Mandatory=$false)]
        [switch]$SuppressLogs = $true
    )
    
    $service = [OpenQA.Selenium.Chrome.ChromeDriverService]::CreateDefaultService($ChromeDriverPath)
    
    if ($SuppressLogs) {
        $service.HideCommandPromptWindow = $true
        $service.SuppressInitialDiagnosticInformation = $true
    }
    
    return $service
}
