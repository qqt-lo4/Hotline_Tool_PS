function Set-SeleniumBrowserVisibility {
    <#
    .SYNOPSIS
        Hides, shows, or minimizes the Selenium browser window.

    .DESCRIPTION
        This function controls the visibility of the Selenium browser window.
        It finds the Chrome window associated with the Selenium driver by
        enumerating windows and matching by child process, URL domain, or
        exclusion patterns. Uses Get-Window and Set-WindowVisibility from
        PSSomeGUIThings and Get-ProcessChildProcess from PSSomeSystemThings.

    .PARAMETER Driver
        Selenium driver instance

    .PARAMETER Hide
        Switch to hide the browser window

    .PARAMETER Show
        Switch to show the browser window

    .PARAMETER Minimize
        Switch to minimize the browser window

    .OUTPUTS
        [bool]
        True if the action succeeded, False otherwise

    .EXAMPLE
        Set-SeleniumBrowserVisibility -Driver $driver -Hide
        Completely hides the browser window

    .EXAMPLE
        Set-SeleniumBrowserVisibility -Driver $driver -Show
        Shows the browser window

    .EXAMPLE
        Set-SeleniumBrowserVisibility -Driver $driver -Minimize
        Minimizes the browser window

    .NOTES
        Author  : Loïc Ade
        Version : 1.1.0
        Requires PSSomeGUIThings (Get-Window, Set-WindowVisibility) and
        PSSomeSystemThings (Get-ProcessChildProcess).

        Version History:
            1.0.0 - Initial version with inline Win32 API calls
            1.1.0 - Refactored to use Get-Window, Set-WindowVisibility, Get-ProcessChildProcess
    #>

    [CmdletBinding()]
    param(
        [Parameter(Mandatory=$true)]
        [object]$Driver,

        [Parameter(Mandatory, ParameterSetName = 'Hide')]
        [switch]$Hide,

        [Parameter(Mandatory, ParameterSetName = 'Show')]
        [switch]$Show,

        [Parameter(Mandatory, ParameterSetName = 'Minimize')]
        [switch]$Minimize
    )

    try {
        # Get all Chrome/Chromium windows from current process and its children
        $chromeClassPatterns = @("Chrome_WidgetWin_1", "Chrome_WidgetWin_0", "Chrome_RenderWidgetHostHWND", "ChromiumWidgetWin_1")

        $chromeWindows = Get-Window -IncludeHidden -ProcessId $PID -IncludeChildren -ExcludeEmptyTitle |
            Where-Object { $_.ClassName -in $chromeClassPatterns }

        # Debug: display found windows
        if ($chromeWindows.Count -gt 0) {
            Write-Verbose "Chrome windows found: $($chromeWindows.Count)"
            foreach ($window in $chromeWindows) {
                $childStatus = if ($window.IsChildProcess) { "[CHILD]" } else { "[EXTERNAL]" }
                Write-Verbose "  - $childStatus Handle: $($window.Handle), Title: '$($window.Title)', PID: $($window.ProcessId)"
            }
        } else {
            Write-Verbose "No Chrome window found"

            # In verbose mode, list all Chrome-related windows for diagnostics
            if ($VerbosePreference -eq 'Continue') {
                Write-Verbose "=== Diagnostics: All Chrome windows ==="
                $allChromeWindows = Get-Window -IncludeHidden -ExcludeEmptyTitle |
                    Where-Object { $_.ClassName -match "Chrome" -or $_.Title -match "Chrome|chrome" }
                foreach ($w in $allChromeWindows) {
                    Write-Verbose "  Window: '$($w.Title)' (Class: '$($w.ClassName)', PID: $($w.ProcessId))"
                }
            }
        }

        if ($chromeWindows.Count -eq 0) {
            Write-Warning "No Chrome window found"
            return $false
        }

        # Select best window, prioritizing child processes
        $targetWindow = $null

        # Priority 1: PowerShell child processes
        $childWindows = $chromeWindows | Where-Object { $_.IsChildProcess }
        if ($childWindows.Count -gt 0) {
            $targetWindow = $childWindows[0]
            Write-Verbose "Window selected (child process): '$($targetWindow.Title)'"
        }

        # Priority 2: If no child process, use URL/domain matching logic
        if (-not $targetWindow) {
            $currentUrl = ""
            try {
                $currentUrl = $Driver.Url
            } catch {}

            if ($currentUrl) {
                $uri = [System.Uri]$currentUrl
                $domain = $uri.Host -replace '^www\.', ''
                $domainParts = $domain -split '\.'

                $matchingWindows = $chromeWindows | Where-Object {
                    $title = $_.Title.ToLower()
                    $domainMatch = $false

                    if ($title -match [regex]::Escape($domain.ToLower())) {
                        $domainMatch = $true
                    }

                    foreach ($part in $domainParts) {
                        if ($part.Length -gt 3 -and $title -match [regex]::Escape($part.ToLower())) {
                            $domainMatch = $true
                            break
                        }
                    }

                    return $domainMatch
                }

                if ($matchingWindows.Count -gt 0) {
                    $targetWindow = $matchingWindows[0]
                    Write-Verbose "Window selected (domain match): '$($targetWindow.Title)'"
                }
            }
        }

        # Priority 3: Exclude known development tools
        if (-not $targetWindow) {
            $devToolPatterns = @(
                "Visual Studio", "VS Code", "PowerShell", "Podman", "Docker",
                "Teams", "Outlook", "OneNote", "Excel", "Word", "PowerPoint",
                "Slack", "Discord", "Spotify", "Netflix", "YouTube",
                "GitHub", "Stack Overflow", "MDN", "W3Schools"
            )

            $nonDevWindows = $chromeWindows | Where-Object {
                $title = $_.Title
                $isDevTool = $false

                foreach ($pattern in $devToolPatterns) {
                    if ($title -match [regex]::Escape($pattern)) {
                        $isDevTool = $true
                        break
                    }
                }

                return -not $isDevTool
            }

            if ($nonDevWindows.Count -gt 0) {
                $targetWindow = $nonDevWindows[0]
                Write-Verbose "Window selected (non-dev tool): '$($targetWindow.Title)'"
            }
        }

        # Priority 4: Take the first available window
        if (-not $targetWindow) {
            $targetWindow = $chromeWindows[0]
            Write-Verbose "Window selected (first available): '$($targetWindow.Title)'"
        }

        # Apply the requested action
        $visibilityParams = @{ Handle = $targetWindow.Handle }
        switch ($PSCmdlet.ParameterSetName) {
            'Hide'     { $visibilityParams['Hide'] = $true }
            'Show'     { $visibilityParams['Show'] = $true }
            'Minimize' { $visibilityParams['Minimize'] = $true }
        }

        $success = Set-WindowVisibility @visibilityParams

        if ($success) {
            Write-Verbose "Browser $($PSCmdlet.ParameterSetName) applied (Handle: $($targetWindow.Handle))"
        }

        return $success

    } catch {
        Write-Error "Error while controlling visibility: $($_.Exception.Message)"
        return $false
    }
}
