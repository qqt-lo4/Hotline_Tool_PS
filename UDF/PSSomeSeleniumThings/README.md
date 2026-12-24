# PSSomeSeleniumThings

PowerShell module providing Selenium WebDriver utilities: ChromeDriver management, optimized driver and options creation, prerequisites installation and validation, browser automation helpers, and web application authentication with token interception.

## Requirements

- PowerShell 5.1 or later
- Windows operating system
- Google Chrome browser
- Selenium PowerShell module (`Install-Module Selenium`)
- ChromeDriver compatible with the installed Chrome version

## Installation

Import the module from the `UDF` directory:

```powershell
Import-Module "G:\Scripts\PowerShell\UDF\PSSomeSeleniumThings"
```

## Functions

### Other (15)

| Function | Description |
|---|---|
| `Clear-OldChromeDrivers` | Cleans up old ChromeDriver installations to avoid version conflicts |
| `Connect-WebApplicationWithSelenium` | Connects to a web application via Selenium to retrieve authentication tokens and cookies |
| `Get-ChromeDriverLocations` | Displays diagnostic information about all ChromeDriver installations on the system |
| `Get-JavaScriptHideAutomation` | Returns a JavaScript snippet to hide browser automation indicators |
| `Get-JavaScriptTokenInterceptor` | Returns a JavaScript snippet to intercept Bearer tokens from XHR/fetch calls |
| `Get-SeleniumInfo` | Displays comprehensive information about the current Selenium installation |
| `Install-SeleniumPrerequisites` | Installs all Selenium prerequisites (module, Chrome, ChromeDriver, PATH) |
| `New-OptimizedChromeDriverService` | Creates an optimized ChromeDriver service with suppressed logs |
| `New-OptimizedChromeOptions` | Creates optimized Chrome options with minimal UI and suppressed logs |
| `New-OptimizedSeleniumDriver` | Creates a complete Selenium driver with optimized configuration and window management |
| `Remove-AllOldChromeDrivers` | Forcefully removes all obsolete ChromeDriver installations |
| `Repair-ChromeDriverCompatibility` | Detects and fixes Chrome/ChromeDriver version incompatibilities |
| `Set-SeleniumBrowserVisibility` | Hides, shows, or minimizes the Selenium browser window using Windows APIs |
| `Test-SeleniumPrerequisites` | Checks if all Selenium prerequisites are correctly installed and configured |
| `Write-TestSeleniumPrerequisitesResults` | Displays formatted Selenium prerequisites test results |

## Usage

```powershell
# Install all prerequisites
Install-SeleniumPrerequisites

# Check prerequisites status
$result = Test-SeleniumPrerequisites
Write-TestSeleniumPrerequisitesResults -TestResult $result

# Fix Chrome/ChromeDriver version mismatch
Repair-ChromeDriverCompatibility

# Create an optimized Selenium driver
$driver = New-OptimizedSeleniumDriver -Url "https://app.example.com" -CenterWindow

# Connect to a web app and retrieve auth tokens
$session = Connect-WebApplicationWithSelenium -Url "https://app.example.com" -Credential (Get-Credential)

# Hide the browser window after authentication
Set-SeleniumBrowserVisibility -Driver $driver -Hide
```

## License

This project is licensed under the [PolyForm Noncommercial License 1.0.0](LICENSE).

## Author

Loïc Ade
