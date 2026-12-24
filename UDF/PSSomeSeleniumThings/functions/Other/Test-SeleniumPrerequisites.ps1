function Test-SeleniumPrerequisites {
    <#
    .SYNOPSIS
        Checks if all Selenium prerequisites are correctly installed and configured.

    .DESCRIPTION
        This function silently checks if all Selenium prerequisites are correctly installed:
        - Selenium PowerShell module presence
        - Google Chrome installation
        - ChromeDriver presence and compatibility
        - PATH configuration
        - Functional Selenium test

        Returns a detailed hashtable with status, health score, issues, and recommendations.

    .PARAMETER FixIssues
        Switch to automatically attempt to fix detected issues.

    .OUTPUTS
        [Hashtable] Detailed test results including:
        - Overall: Status, Issues, Recommendations, HealthScore
        - SeleniumModule: Installation status and details
        - Chrome: Installation status and version
        - ChromeDriver: Installation status and version
        - PATH: ChromeDriver PATH configuration
        - Compatibility: Chrome/ChromeDriver version compatibility
        - FunctionalTest: Headless browser test results

    .EXAMPLE
        $result = Test-SeleniumPrerequisites
        Write-TestSeleniumPrerequisitesResults -TestResult $result

    .EXAMPLE
        $result = Test-SeleniumPrerequisites -FixIssues
        if ($result.Overall.Status -eq 'Ready') { Write-Host "✅ Ready!" }

    .NOTES
        Author  : Loïc Ade
        Version : 1.0.0
    #>
    
    [CmdletBinding()]
    param(
        [Parameter(Mandatory=$false)]
        [switch]$FixIssues
    )
    
    begin {
        $checkResult = @{
            'Overall' = @{ 
                'Status' = 'Unknown'
                'Issues' = @()
                'Recommendations' = @()
                'HealthScore' = 0
                'TestTimestamp' = Get-Date
            }
            'SeleniumModule' = @{ 'Status' = 'NotFound'; 'Details' = @{} }
            'Chrome' = @{ 'Status' = 'NotFound'; 'Details' = @{} }
            'ChromeDriver' = @{ 'Status' = 'NotFound'; 'Details' = @{} }
            'PATH' = @{ 'Status' = 'NotConfigured'; 'Details' = @{} }
            'Compatibility' = @{ 'Status' = 'Unknown'; 'Details' = @{} }
            'FunctionalTest' = @{ 'Status' = 'NotTested'; 'Details' = @{} }
        }
    }
    
    process {
        # 1. Check Selenium module
        try {
            $seleniumModule = Get-Module -ListAvailable -Name Selenium | Select-Object -First 1
            if ($seleniumModule) {
                $checkResult.SeleniumModule.Status = 'Found'
                $checkResult.SeleniumModule.Details = @{
                    'Version' = $seleniumModule.Version.ToString()
                    'Path' = $seleniumModule.ModuleBase
                    'Author' = $seleniumModule.Author
                    'Description' = $seleniumModule.Description
                    'CompanyName' = $seleniumModule.CompanyName
                }
            } else {
                $checkResult.SeleniumModule.Status = 'NotFound'
                $checkResult.Overall.Issues += "Selenium module not installed"
                $checkResult.Overall.Recommendations += "Run: Install-SeleniumPrerequisites"
            }
        } catch {
            $checkResult.SeleniumModule.Status = 'Error'
            $checkResult.SeleniumModule.Details.Error = $_.Exception.Message
            $checkResult.SeleniumModule.Details.ErrorType = $_.Exception.GetType().Name
            $checkResult.Overall.Issues += "Error checking Selenium module"
        }
        
        # 2. Check Chrome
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
                    $checkResult.Chrome.Status = 'Found'
                    $checkResult.Chrome.Details = @{
                        'Version' = $chromeVersion
                        'Path' = $path
                        'MajorVersion' = $chromeVersion.Split('.')[0]
                        'FileSize' = (Get-Item $path).Length
                        'LastModified' = (Get-Item $path).LastWriteTime
                        'ProductName' = (Get-ItemProperty $path).VersionInfo.ProductName
                    }
                    $chromeFound = $true
                    break
                } catch {
                    continue
                }
            }
        }
        
        if (-not $chromeFound) {
            $checkResult.Chrome.Status = 'NotFound'
            $checkResult.Overall.Issues += "Google Chrome not installed"
            $checkResult.Overall.Recommendations += "Install Chrome or use Install-SeleniumPrerequisites"
        }
        
        # 3. Check ChromeDriver
        # Search in PATH
        $chromeDriverInPath = $null
        try {
            $chromeDriverInPath = Get-Command chromedriver -ErrorAction SilentlyContinue
        } catch {}
        
        # Search in common locations
        $chromeDriverPaths = @()
        if ($chromeDriverInPath) {
            $chromeDriverPaths += $chromeDriverInPath.Source
        }
        $chromeDriverPaths += @(
            "${env:ProgramFiles}\ChromeDriver\chromedriver.exe",
            "${env:USERPROFILE}\ChromeDriver\chromedriver.exe",
            "${env:LOCALAPPDATA}\ChromeDriver\chromedriver.exe"
        )
        
        $chromeDriverFound = $false
        foreach ($path in $chromeDriverPaths) {
            if (Test-Path $path) {
                try {
                    $driverVersion = & $path --version 2>$null
                    if ($driverVersion) {
                        $checkResult.ChromeDriver.Status = 'Found'
                        $checkResult.ChromeDriver.Details = @{
                            'Version' = $driverVersion.Trim()
                            'Path' = $path
                            'InPath' = ($path -eq $chromeDriverInPath.Source)
                            'FileSize' = (Get-Item $path).Length
                            'LastModified' = (Get-Item $path).LastWriteTime
                        }
                        
                        # Extract ChromeDriver major version
                        if ($driverVersion -match 'ChromeDriver (\d+)\.') {
                            $checkResult.ChromeDriver.Details.MajorVersion = $matches[1]
                        }
                        
                        $chromeDriverFound = $true
                        break
                    }
                } catch {
                    continue
                }
            }
        }
        
        if (-not $chromeDriverFound) {
            $checkResult.ChromeDriver.Status = 'NotFound'
            $checkResult.Overall.Issues += "ChromeDriver not installed or not accessible"
            $checkResult.Overall.Recommendations += "Use Install-SeleniumPrerequisites to install ChromeDriver"
        }
        
        # 4. Check PATH
        if ($chromeDriverFound) {
            if ($checkResult.ChromeDriver.Details.InPath) {
                $checkResult.PATH.Status = 'Configured'
                $checkResult.PATH.Details = @{
                    'ChromeDriverInPath' = $true
                    'PathEntry' = (Split-Path $checkResult.ChromeDriver.Details.Path)
                }
            } else {
                $checkResult.PATH.Status = 'NotConfigured'
                $checkResult.PATH.Details = @{
                    'ChromeDriverInPath' = $false
                    'ChromeDriverLocation' = $checkResult.ChromeDriver.Details.Path
                }
                $checkResult.Overall.Issues += "ChromeDriver not accessible via PATH"
                $checkResult.Overall.Recommendations += "Add ChromeDriver directory to PATH"
            }
        } else {
            $checkResult.PATH.Status = 'NotApplicable'
            $checkResult.PATH.Details = @{
                'Reason' = 'ChromeDriver not found'
            }
        }
        
        # 5. Check compatibility
        if ($chromeFound -and $chromeDriverFound) {
            try {
                $chromeMajorVersion = $checkResult.Chrome.Details.MajorVersion
                $driverMajorVersion = $checkResult.ChromeDriver.Details.MajorVersion
                
                if ($driverMajorVersion) {
                    $checkResult.Compatibility.Details = @{
                        'ChromeVersion' = $chromeMajorVersion
                        'DriverVersion' = $driverMajorVersion
                        'Match' = ($chromeMajorVersion -eq $driverMajorVersion)
                    }
                    
                    if ($chromeMajorVersion -eq $driverMajorVersion) {
                        $checkResult.Compatibility.Status = 'Compatible'
                    } else {
                        $checkResult.Compatibility.Status = 'Incompatible'
                        $checkResult.Overall.Issues += "ChromeDriver version incompatible with Chrome"
                        $checkResult.Overall.Recommendations += "Update ChromeDriver with Install-SeleniumPrerequisites -Force"
                    }
                } else {
                    $checkResult.Compatibility.Status = 'Unknown'
                    $checkResult.Compatibility.Details = @{
                        'ChromeVersion' = $chromeMajorVersion
                        'DriverVersion' = 'Unknown'
                        'Reason' = 'Unable to determine ChromeDriver version'
                    }
                }
            } catch {
                $checkResult.Compatibility.Status = 'Error'
                $checkResult.Compatibility.Details = @{
                    'Error' = $_.Exception.Message
                    'ErrorType' = $_.Exception.GetType().Name
                }
            }
        } else {
            $checkResult.Compatibility.Status = 'NotApplicable'
            $checkResult.Compatibility.Details = @{
                'Reason' = 'Chrome or ChromeDriver missing'
                'ChromeFound' = $chromeFound
                'ChromeDriverFound' = $chromeDriverFound
            }
        }
        
        # 6. Functional test
        if ($checkResult.SeleniumModule.Status -eq 'Found' -and $chromeDriverFound) {
            try {
                Import-Module Selenium -Force -ErrorAction Stop
                
                $chromeOptions = New-Object OpenQA.Selenium.Chrome.ChromeOptions
                $chromeOptions.AddArgument("--headless")
                $chromeOptions.AddArgument("--no-sandbox")
                $chromeOptions.AddArgument("--disable-dev-shm-usage")
                $chromeOptions.AddArgument("--disable-gpu")
                $chromeOptions.AddArgument("--disable-extensions")
                
                $testStartTime = Get-Date
                $driver = New-Object OpenQA.Selenium.Chrome.ChromeDriver($chromeOptions)
                $driver.Navigate().GoToUrl("about:blank")
                $title = $driver.Title
                $url = $driver.Url
                $driver.Quit()
                $testEndTime = Get-Date
                $testDuration = ($testEndTime - $testStartTime).TotalMilliseconds
                
                $checkResult.FunctionalTest.Status = 'Passed'
                $checkResult.FunctionalTest.Details = @{
                    'TestUrl' = 'about:blank'
                    'Success' = $true
                    'Title' = $title
                    'FinalUrl' = $url
                    'Duration' = $testDuration
                    'DurationFormatted' = "$([math]::Round($testDuration, 2)) ms"
                    'TestStartTime' = $testStartTime
                    'TestEndTime' = $testEndTime
                }
                
            } catch {
                $checkResult.FunctionalTest.Status = 'Failed'
                $checkResult.FunctionalTest.Details = @{
                    'Success' = $false
                    'Error' = $_.Exception.Message
                    'ErrorType' = $_.Exception.GetType().Name
                    'InnerException' = if ($_.Exception.InnerException) { $_.Exception.InnerException.Message } else { $null }
                }
                $checkResult.Overall.Issues += "Selenium functional test failed"
                $checkResult.Overall.Recommendations += "Check installation with Install-SeleniumPrerequisites -Force"
            }
        } else {
            $checkResult.FunctionalTest.Status = 'Skipped'
            $checkResult.FunctionalTest.Details = @{
                'Reason' = 'Missing prerequisites'
                'SeleniumModuleFound' = ($checkResult.SeleniumModule.Status -eq 'Found')
                'ChromeDriverFound' = $chromeDriverFound
            }
        }
        
        # 7. Automatic fix if requested
        if ($FixIssues -and $checkResult.Overall.Issues.Count -gt 0) {
            try {
                $installResult = Install-SeleniumPrerequisites -Force
                if ($installResult.TestPassed) {
                    # Re-check after fix
                    return Test-SeleniumPrerequisites
                } else {
                    $checkResult.Overall.Issues += "Partial automatic fix"
                    $checkResult.Overall.Recommendations += "Manual verification recommended"
                }
            } catch {
                $checkResult.Overall.Issues += "Automatic fix failed"
                $checkResult.Overall.Recommendations += "Manual fix required"
                $checkResult.FunctionalTest.Details.AutoFixError = $_.Exception.Message
            }
        }
        
        # 8. Determine overall status and health score
        $criticalComponents = @('SeleniumModule', 'Chrome', 'ChromeDriver')
        $allCriticalOK = $true
        
        foreach ($component in $criticalComponents) {
            if ($checkResult[$component].Status -notin @('Found', 'Configured')) {
                $allCriticalOK = $false
                break
            }
        }
        
        if ($allCriticalOK -and $checkResult.FunctionalTest.Status -eq 'Passed') {
            $checkResult.Overall.Status = 'Ready'
        } elseif ($allCriticalOK) {
            $checkResult.Overall.Status = 'PartiallyReady'
        } else {
            $checkResult.Overall.Status = 'NotReady'
        }
        
        # Calculate health score
        $healthScore = 0
        $maxScore = 6
        
        if ($checkResult.SeleniumModule.Status -eq 'Found') { $healthScore++ }
        if ($checkResult.Chrome.Status -eq 'Found') { $healthScore++ }
        if ($checkResult.ChromeDriver.Status -eq 'Found') { $healthScore++ }
        if ($checkResult.PATH.Status -eq 'Configured') { $healthScore++ }
        if ($checkResult.Compatibility.Status -eq 'Compatible') { $healthScore++ }
        if ($checkResult.FunctionalTest.Status -eq 'Passed') { $healthScore++ }
        
        $checkResult.Overall.HealthScore = [math]::Round(($healthScore / $maxScore) * 100, 1)
        
        # Add useful metadata
        $checkResult.Overall.ComponentCount = $criticalComponents.Count
        $checkResult.Overall.ComponentsReady = $criticalComponents | Where-Object { $checkResult[$_].Status -eq 'Found' } | Measure-Object | Select-Object -ExpandProperty Count
        $checkResult.Overall.IssueCount = $checkResult.Overall.Issues.Count
        $checkResult.Overall.RecommendationCount = $checkResult.Overall.Recommendations.Count
    }
    
    end {
        return $checkResult
    }
}
