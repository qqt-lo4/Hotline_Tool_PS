function Get-SeleniumInfo {
    <#
    .SYNOPSIS
        Displays comprehensive information about the current Selenium installation

    .DESCRIPTION
        Provides a detailed overview of all installed Selenium components, their versions,
        installation paths, compatibility status, and system information.

    .PARAMETER ExportToFile
        Path to export the information to a JSON file.

    .OUTPUTS
        [Hashtable]. Detailed information about Selenium components and system configuration.

    .EXAMPLE
        Get-SeleniumInfo

    .EXAMPLE
        Get-SeleniumInfo -ExportToFile "C:\temp\selenium-info.json"

    .NOTES
        Author  : Loïc Ade
        Version : 1.0.0
    #>
    
    [CmdletBinding()]
    param(
        [Parameter(Mandatory=$false)]
        [string]$ExportToFile
    )
    
    Write-Host "📊 Collecting Selenium information..." -ForegroundColor Cyan
    
    # Use the test function to collect information
    $info = Test-SeleniumPrerequisites -Detailed
    
    # Add additional system information
    $info.SystemInfo = @{
        'PowerShellVersion' = $PSVersionTable.PSVersion.ToString()
        'OS' = [System.Environment]::OSVersion.ToString()
        'Architecture' = [System.Environment]::Is64BitOperatingSystem
        'UserDomain' = [System.Environment]::UserDomainName
        'UserName' = [System.Environment]::UserName
        'MachineName' = [System.Environment]::MachineName
        'Timestamp' = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    }
    
    # Relevant environment variable information
    $info.EnvironmentInfo = @{
        'PATH_ContainsChromeDriver' = ($env:PATH -split ';' | Where-Object { $_ -like '*ChromeDriver*' }).Count -gt 0
        'TEMP' = $env:TEMP
        'ProgramFiles' = $env:ProgramFiles
        'UserProfile' = $env:USERPROFILE
    }
    
    # Formatted display
    Write-Host "`n🖥️ System information:" -ForegroundColor Cyan
    Write-Host "  OS: $($info.SystemInfo.OS)" -ForegroundColor Gray
    Write-Host "  PowerShell: $($info.SystemInfo.PowerShellVersion)" -ForegroundColor Gray
    Write-Host "  Architecture: $(if($info.SystemInfo.Architecture){'64-bit'}else{'32-bit'})" -ForegroundColor Gray
    Write-Host "  User: $($info.SystemInfo.UserDomain)\$($info.SystemInfo.UserName)" -ForegroundColor Gray
    Write-Host "  Machine: $($info.SystemInfo.MachineName)" -ForegroundColor Gray
    Write-Host "  Timestamp: $($info.SystemInfo.Timestamp)" -ForegroundColor Gray
    
    # Export to file if requested
    if ($ExportToFile) {
        try {
            $info | ConvertTo-Json -Depth 10 | Out-File -FilePath $ExportToFile -Encoding UTF8
            Write-Host "`n💾 Information exported to: $ExportToFile" -ForegroundColor Green
        } catch {
            Write-Error "Unable to export to $ExportToFile : $($_.Exception.Message)"
        }
    }
    
    return $info
}
