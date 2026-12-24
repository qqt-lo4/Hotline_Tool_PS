function Write-TestSeleniumPrerequisitesResults {
    <#
    .SYNOPSIS
        Displays formatted Selenium prerequisites test results

    .DESCRIPTION
        Takes the output of Test-SeleniumPrerequisites and displays it in a clear,
        color-coded format in the console. Supports normal, detailed, and compact views.

    .PARAMETER TestResult
        The hashtable returned by Test-SeleniumPrerequisites.

    .PARAMETER Detailed
        Show detailed information for each component.

    .PARAMETER Compact
        Show a compact one-line-per-component view.

    .OUTPUTS
        None. Displays results to the console.

    .EXAMPLE
        $result = Test-SeleniumPrerequisites
        Write-TestSeleniumPrerequisitesResults -TestResult $result

    .EXAMPLE
        $result = Test-SeleniumPrerequisites
        Write-TestSeleniumPrerequisitesResults -TestResult $result -Detailed

    .EXAMPLE
        $result = Test-SeleniumPrerequisites
        Write-TestSeleniumPrerequisitesResults -TestResult $result -Compact

    .NOTES
        Author  : Loïc Ade
        Version : 1.0.0
    #>
    
    [CmdletBinding()]
    param(
        [Parameter(Mandatory=$true)]
        [hashtable]$TestResult,
        
        [Parameter(Mandatory=$false)]
        [switch]$Detailed,
        
        [Parameter(Mandatory=$false)]
        [switch]$Compact
    )
    
    if (-not $TestResult -or -not $TestResult.ContainsKey('Overall')) {
        Write-Error "Invalid test result. Use Test-SeleniumPrerequisites to generate a valid result."
        return
    }
    
    if ($Compact) {
        # Compact display
        Write-Host "🔍 Selenium Prerequisites Check" -ForegroundColor Cyan
        
        $statusColor = switch ($TestResult.Overall.Status) {
            'Ready' { 'Green' }
            'PartiallyReady' { 'Yellow' }
            'NotReady' { 'Red' }
            default { 'Gray' }
        }
        
        $statusIcon = switch ($TestResult.Overall.Status) {
            'Ready' { '✅' }
            'PartiallyReady' { '⚠️' }
            'NotReady' { '❌' }
            default { '❓' }
        }
        
        Write-Host "$statusIcon Status: $($TestResult.Overall.Status) ($($TestResult.Overall.HealthScore)%)" -ForegroundColor $statusColor
        
        $components = @(
            @{ Name = 'Selenium'; Key = 'SeleniumModule' },
            @{ Name = 'Chrome'; Key = 'Chrome' },
            @{ Name = 'ChromeDriver'; Key = 'ChromeDriver' },
            @{ Name = 'PATH'; Key = 'PATH' },
            @{ Name = 'Compatibility'; Key = 'Compatibility' },
            @{ Name = 'Test'; Key = 'FunctionalTest' }
        )
        
        $statusLine = $components | ForEach-Object {
            $status = $TestResult[$_.Key].Status
            $icon = switch ($status) {
                'Found' { '✅' }
                'Configured' { '✅' }
                'Passed' { '✅' }
                'Compatible' { '✅' }
                'NotFound' { '❌' }
                'NotConfigured' { '⚠️' }
                'Failed' { '❌' }
                'Incompatible' { '❌' }
                'Skipped' { '⏭️' }
                'NotApplicable' { '➖' }
                'Unknown' { '❓' }
                'Error' { '⚠️' }
                default { '❓' }
            }
            "$($_.Name):$icon"
        }
        
        Write-Host "Components: $($statusLine -join ' | ')" -ForegroundColor Gray
        
        if ($TestResult.Overall.Issues.Count -gt 0) {
            Write-Host "Issues: $($TestResult.Overall.Issues.Count)" -ForegroundColor Red
        }
        
    } else {
        # Normal or detailed display
        Write-Host "🔍 Checking Selenium prerequisites..." -ForegroundColor Cyan
        
        # Header with overall status
        $statusColor = switch ($TestResult.Overall.Status) {
            'Ready' { 'Green' }
            'PartiallyReady' { 'Yellow' }
            'NotReady' { 'Red' }
            default { 'Gray' }
        }
        
        $statusIcon = switch ($TestResult.Overall.Status) {
            'Ready' { '✅' }
            'PartiallyReady' { '⚠️' }
            'NotReady' { '❌' }
            default { '❓' }
        }
        
        Write-Host "`n📋 Check summary:" -ForegroundColor Cyan
        Write-Host "  Overall status: $statusIcon $($TestResult.Overall.Status)" -ForegroundColor $statusColor
        Write-Host "  Health score: $($TestResult.Overall.HealthScore)%" -ForegroundColor $statusColor
        Write-Host "  Components ready: $($TestResult.Overall.ComponentsReady)/$($TestResult.Overall.ComponentCount)" -ForegroundColor Gray
        Write-Host "  Timestamp: $($TestResult.Overall.TestTimestamp.ToString('yyyy-MM-dd HH:mm:ss'))" -ForegroundColor Gray
        
        # Component details
        Write-Host "`n🔍 Component details:" -ForegroundColor Cyan
        $components = @(
            @{ Name = 'Selenium Module'; Key = 'SeleniumModule' },
            @{ Name = 'Google Chrome'; Key = 'Chrome' },
            @{ Name = 'ChromeDriver'; Key = 'ChromeDriver' },
            @{ Name = 'PATH Configuration'; Key = 'PATH' },
            @{ Name = 'Compatibility'; Key = 'Compatibility' },
            @{ Name = 'Functional Test'; Key = 'FunctionalTest' }
        )
        
        foreach ($comp in $components) {
            $status = $TestResult[$comp.Key].Status
            $icon = switch ($status) {
                'Found' { '✅' }
                'Configured' { '✅' }
                'Passed' { '✅' }
                'Compatible' { '✅' }
                'NotFound' { '❌' }
                'NotConfigured' { '⚠️' }
                'Failed' { '❌' }
                'Incompatible' { '❌' }
                'Skipped' { '⏭️' }
                'NotApplicable' { '➖' }
                'Unknown' { '❓' }
                'Error' { '⚠️' }
                default { '❓' }
            }
            
            Write-Host "  $icon $($comp.Name): $status" -ForegroundColor Gray
            
            # Additional details if requested
            if ($Detailed -and $TestResult[$comp.Key].Details.Count -gt 0) {
                foreach ($detail in $TestResult[$comp.Key].Details.GetEnumerator()) {
                    if ($detail.Key -notin @('Error', 'ErrorType', 'InnerException', 'AutoFixError')) {
                        $value = $detail.Value
                        if ($value -is [DateTime]) {
                            $value = $value.ToString('yyyy-MM-dd HH:mm:ss')
                        }
                        Write-Host "     $($detail.Key): $value" -ForegroundColor DarkGray
                    }
                }
                
                # Display errors separately
                if ($TestResult[$comp.Key].Details.Error) {
                    Write-Host "     Error: $($TestResult[$comp.Key].Details.Error)" -ForegroundColor Red
                    if ($TestResult[$comp.Key].Details.ErrorType) {
                        Write-Host "     Type: $($TestResult[$comp.Key].Details.ErrorType)" -ForegroundColor Red
                    }
                }
            }
        }
        
        # Identified issues
        if ($TestResult.Overall.Issues.Count -gt 0) {
            Write-Host "`n⚠️ Issues identified ($($TestResult.Overall.Issues.Count)):" -ForegroundColor Yellow
            foreach ($issue in $TestResult.Overall.Issues) {
                Write-Host "  • $issue" -ForegroundColor Red
            }
        }
        
        # Recommendations
        if ($TestResult.Overall.Recommendations.Count -gt 0) {
            Write-Host "`n💡 Recommendations ($($TestResult.Overall.Recommendations.Count)):" -ForegroundColor Cyan
            foreach ($recommendation in $TestResult.Overall.Recommendations) {
                Write-Host "  • $recommendation" -ForegroundColor Yellow
            }
        }
        
        # Conclusion message
        Write-Host ""
        switch ($TestResult.Overall.Status) {
            'Ready' {
                Write-Host "🎉 All Selenium prerequisites are properly installed and functional!" -ForegroundColor Green
                Write-Host "   Health score: $($TestResult.Overall.HealthScore)%" -ForegroundColor Green
            }
            'PartiallyReady' {
                Write-Host "⚠️ Selenium is partially functional (Score: $($TestResult.Overall.HealthScore)%)" -ForegroundColor Yellow
                Write-Host "   Review the recommendations above to optimize the installation." -ForegroundColor Yellow
            }
            'NotReady' {
                Write-Host "❌ Selenium is not ready to use (Score: $($TestResult.Overall.HealthScore)%)" -ForegroundColor Red
                Write-Host "   Run: Install-SeleniumPrerequisites" -ForegroundColor Cyan
            }
        }
    }
}