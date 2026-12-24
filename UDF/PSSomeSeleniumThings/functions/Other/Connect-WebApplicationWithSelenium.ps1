function Connect-WebApplicationWithSelenium {
    <#
    .SYNOPSIS
    Connects to a web application via Selenium to retrieve authentication information.

    .DESCRIPTION
    This function opens a browser to allow interactive authentication
    and automatically retrieves Bearer tokens and session cookies.

    .PARAMETER Url
    Web application URL (mandatory)

    .PARAMETER Credential
    Credentials for auto-fill (optional)

    .PARAMETER ExpectedDomain
    Expected domain after authentication

    .PARAMETER TimeoutSeconds
    Timeout for authentication (default: 300s)

    .PARAMETER ChromeDriverPath
    Path to custom ChromeDriver

    .PARAMETER KeepBrowserOpen
    Keep browser open after retrieval

    .PARAMETER TokenStorageKeys
    Keys to search for in storage for tokens

    .PARAMETER SsoProviders
    SSO providers to detect

    .PARAMETER Headless
    Headless mode (no GUI)

    .PARAMETER Silent
    Silent mode - minimal display (essential messages only)

    .PARAMETER VerySilent
    Very silent mode - no display

    .PARAMETER MaxInteractionWait
    Maximum wait time for manual interaction (default: 60s)

    .PARAMETER MaximizeWindow
    Maximize browser window instead of using default size

    .PARAMETER WindowSize
    Custom window size (format: "width,height", default: "1200,800")

    .PARAMETER CenterWindow
    Center window on screen (default: true)

    .PARAMETER HideAfterAuth
    Hide browser after successful authentication

    .PARAMETER HideAfterUrl
    URL or pattern after which to hide browser automatically

    .OUTPUTS
    Returns a session object containing BearerToken, Cookies, Headers, WebSession, and authentication metadata

    .EXAMPLE
    $session = Connect-WebApplicationWithSelenium -Url "https://varonis.company.com"

    .EXAMPLE
    $session = Connect-WebApplicationWithSelenium -Url "https://varonis.company.com" -Credential $cred -Silent
    # Silent mode with essential messages only

    .EXAMPLE
    $session = Connect-WebApplicationWithSelenium -Url "https://varonis.company.com" -VerySilent
    # Very silent mode with no display

    .EXAMPLE
    $session = Connect-WebApplicationWithSelenium -Url "https://varonis.company.com" -HideAfterAuth
    # Hides the browser after successful authentication

    .EXAMPLE
    $session = Connect-WebApplicationWithSelenium -Url "https://varonis.company.com" -HideAfterUrl "dashboard"
    # Hides the browser when the URL contains "dashboard"

    .NOTES
        Author  : Loïc Ade
        Version : 1.0.0
    #>
    
    [CmdletBinding()]
    param(
        [Parameter(Mandatory=$true)]
        [string]$Url,
        
        [Parameter(Mandatory=$false)]
        [PSCredential]$Credential,
        
        [Parameter(Mandatory=$false)]
        [string]$ExpectedDomain,
        
        [Parameter(Mandatory=$false)]
        [int]$TimeoutSeconds = 300,
        
        [Parameter(Mandatory=$false)]
        [string]$ChromeDriverPath,
        
        [Parameter(Mandatory=$false)]
        [switch]$KeepBrowserOpen,
        
        [Parameter(Mandatory=$false)]
        [string[]]$TokenStorageKeys = @('authToken', 'token', 'bearerToken', 'accessToken', 'access_token', 'jwt', 'varonis_token', 'api_token'),
        
        [Parameter(Mandatory=$false)]
        [string[]]$SsoProviders = @('okta', 'sso', 'auth', 'login', 'signin', 'azure', 'auth0', 'varonis'),
        
        [Parameter(Mandatory=$false)]
        [switch]$Headless,
        
        [Parameter(Mandatory=$false)]
        [switch]$Silent,
        
        [Parameter(Mandatory=$false)]
        [switch]$VerySilent,
        
        [Parameter(Mandatory=$false)]
        [int]$MaxInteractionWait = 60,
        
        [Parameter(Mandatory=$false)]
        [switch]$MaximizeWindow,
        
        [Parameter(Mandatory=$false)]
        [string]$WindowSize = "1200,800",
        
        [Parameter(Mandatory=$false)]
        [switch]$CenterWindow = $true,
        
        [Parameter(Mandatory=$false)]
        [switch]$HideAfterAuth,
        
        [Parameter(Mandatory=$false)]
        [string]$HideAfterUrl
    )
    
    function Write-ConditionalHost {
        param($Message, $Color = "White", $Level = "Normal")
        
        # Level: "Essential" = displayed in Silent mode, "Normal" = displayed only in normal mode
        if ($VerySilent) {
            return  # Display nothing at all
        } elseif ($Silent) {
            if ($Level -eq "Essential") {
                Write-Host $Message -ForegroundColor $Color
            }
        } else {
            Write-Host $Message -ForegroundColor $Color
        }
    }
    
    Write-ConditionalHost "🚀 Connecting to web application via Selenium..." -Color Cyan -Level "Essential"
    Write-ConditionalHost "📍 Target URL: $Url" -Color Gray
    
    # Determine the expected domain
    if (-not $ExpectedDomain) {
        $uri = [System.Uri]$Url
        $ExpectedDomain = $uri.Host
        Write-ConditionalHost "🎯 Expected domain: $ExpectedDomain" -Color Gray
    }
    
    $driver = $null
    $lastUrl = ""
    
    try {
        # Import Selenium
        Import-Module Selenium -Force -ErrorAction Stop -WarningAction SilentlyContinue
        
        # Create the optimized Selenium driver with all configuration
        $driver = New-OptimizedSeleniumDriver -Url $Url -Headless:$Headless -ChromeDriverPath $ChromeDriverPath -WindowSize $WindowSize -MaximizeWindow:$MaximizeWindow -CenterWindow:$CenterWindow
        
        if (-not $driver) {
            throw "Unable to create the Selenium driver"
        }
        
        Write-ConditionalHost "✓ Browser initialized and configured" -Color Green
        
        # Navigate to the application
        Write-ConditionalHost "🌐 Navigating to the application..." -Color Cyan
        $driver.Navigate().GoToUrl($Url)
        Start-Sleep -Seconds 3

        # Inject the interception script
        try {
            $interceptScript = Get-JavaScriptTokenInterceptor
            $driver.ExecuteScript($interceptScript)
            Write-ConditionalHost "✓ Interception script injected" -Color Green
        } catch {
            Write-ConditionalHost "⚠️ Script injection error: $($_.Exception.Message)" -Color Yellow
        }
        
        # Automatic authentication if credentials provided
        if ($Credential) {
            Write-ConditionalHost "🔐 Attempting automatic authentication..." -Color Cyan

            # Wait for an SSO page
            $ssoDetected = $false
            for ($i = 0; $i -lt 10; $i++) {
                try {
                    $currentUrl = $driver.Url.ToLower()
                    foreach ($provider in $SsoProviders) {
                        if ($currentUrl -match $provider) {
                            $ssoDetected = $true
                            Write-ConditionalHost "✓ SSO detected: $provider" -Color Green
                            break
                        }
                    }
                    if ($ssoDetected) { break }
                    Start-Sleep -Seconds 1
                } catch {
                    break
                }
            }
            
            if ($ssoDetected) {
                Start-Sleep -Seconds 2  # Wait for page to load

                # Fill in the fields
                $usernameSelectors = @("input[name='username']", "input[type='email']", "#username", "input[placeholder*='email' i]", "input[placeholder*='username' i]")
                foreach ($selector in $usernameSelectors) {
                    try {
                        $field = $driver.FindElement([OpenQA.Selenium.By]::CssSelector($selector))
                        if ($field.Enabled -and $field.Displayed) {
                            $field.Clear()
                            $field.SendKeys($Credential.UserName)
                            Write-ConditionalHost "✓ Username entered" -Color Green

                            # Find the Next button or submit
                            try {
                                $nextButton = $driver.FindElement([OpenQA.Selenium.By]::CssSelector("input[type='submit'], button[type='submit']"))
                                if ($nextButton.Enabled -and $nextButton.Displayed) {
                                    $nextButton.Click()
                                    Start-Sleep -Seconds 2
                                }
                            } catch {
                                $field.SendKeys([OpenQA.Selenium.Keys]::Enter)
                                Start-Sleep -Seconds 2
                            }
                            break
                        }
                    } catch { continue }
                }


                # Wait and fill in the password
                Start-Sleep -Seconds 2
                $passwordSelectors = @("input[name='password']", "input[type='password']", "#password")
                foreach ($selector in $passwordSelectors) {
                    try {
                        $field = $driver.FindElement([OpenQA.Selenium.By]::CssSelector($selector))
                        if ($field.Enabled -and $field.Displayed) {
                            $field.Clear()
                            $field.SendKeys($Credential.GetNetworkCredential().Password)
                            $field.SendKeys([OpenQA.Selenium.Keys]::Enter)
                            Write-ConditionalHost "✓ Password entered and submitted" -Color Green
                            break
                        }
                    } catch { continue }
                }
            }
        }
        
        # User instructions
        if (-not $Headless) {
            Write-ConditionalHost "👤 Please complete authentication in the browser..." -Color Yellow -Level "Essential"
            Write-ConditionalHost "⏳ Monitoring authentication... (Timeout: $TimeoutSeconds seconds)" -Color Cyan -Level "Essential"
        }

        # Monitor authentication
        $startTime = Get-Date
        $authenticated = $false
        $bearerToken = $null
        $sessionCookies = @{}
        
        do {
            Start-Sleep -Seconds 2
            
            try {
                $currentUrl = $driver.Url
                
                # Check that the browser is still open
                $windowHandles = $driver.WindowHandles
                if ($windowHandles.Count -eq 0) {
                    Write-ConditionalHost "❌ Browser closed by user" -Color Red
                    return $null
                }
            } catch {
                if ($_.Exception.Message -match "no such window|invalid session|chrome not reachable") {
                    Write-ConditionalHost "❌ Connection closed" -Color Red
                    return $null
                }
                throw
            }
            
            if (-not $Silent -and -not $VerySilent -and $currentUrl -ne $lastUrl) {
                Write-Host "URL: $currentUrl" -ForegroundColor Gray
                $lastUrl = $currentUrl
                
                # Check if we should hide the browser at this URL
                if ($HideAfterUrl -and $currentUrl -match [regex]::Escape($HideAfterUrl)) {
                    Write-ConditionalHost "🙈 Hiding browser (URL reached: $HideAfterUrl)" -Color Cyan
                    try {
                        $hideResult = Set-SeleniumBrowserVisibility -Driver $driver -Hide
                        if (-not $hideResult) {
                            Write-ConditionalHost "⚠️ Unable to hide browser automatically" -Color Yellow
                        }
                    } catch {
                        Write-ConditionalHost "⚠️ Hide error: $($_.Exception.Message)" -Color Yellow
                    }
                }


                # Reinject the script at each page change
                try {
                    $interceptScript = Get-JavaScriptTokenInterceptor
                    $driver.ExecuteScript($interceptScript)
                } catch {}
            }
            
            # Check if we are on the target application
            if ($currentUrl -match [regex]::Escape($ExpectedDomain)) {
                $isStillSso = $false
                foreach ($provider in $SsoProviders) {
                    if ($currentUrl.ToLower() -match $provider) {
                        $isStillSso = $true
                        break
                    }
                }
                
                if (-not $isStillSso) {
                    try {
                        $readyState = $driver.ExecuteScript("return document.readyState")
                        if ($readyState -eq "complete") {
                            Write-ConditionalHost "✅ Successful authentication detected!" -Color Green
                            $authenticated = $true

                            # Hide the browser if requested
                            if ($HideAfterAuth) {
                                Write-ConditionalHost "🙈 Hiding browser after authentication" -Color Cyan
                                try {
                                    $hideResult = Set-SeleniumBrowserVisibility -Driver $driver -Hide
                                    if (-not $hideResult) {
                                        Write-ConditionalHost "⚠️ Unable to hide browser automatically" -Color Yellow
                                    }
                                } catch {
                                    Write-ConditionalHost "⚠️ Hide error: $($_.Exception.Message)" -Color Yellow
                                }
                            }


                            # Token retrieval
                            Write-ConditionalHost "🔍 Retrieving token..." -Color Cyan

                            # 1. Check storage FIRST
                            try {
                                $storageToken = $driver.ExecuteScript("return window.checkStorage();")
                                if ($storageToken) {
                                    $bearerToken = $storageToken
                                    Write-ConditionalHost "✓ Token found in storage" -Color Green
                                }
                            } catch {}


                            # 2. Check interception
                            if (-not $bearerToken) {
                                try {
                                    $interceptedToken = $driver.ExecuteScript("return window.capturedToken;")
                                    if ($interceptedToken) {
                                        $bearerToken = $interceptedToken
                                        Write-ConditionalHost "✓ Token intercepted" -Color Green
                                    }
                                } catch {}
                            }


                            # 3. Trigger requests
                            if (-not $bearerToken) {
                                Write-ConditionalHost "🔄 Triggering requests..." -Color Cyan
                                try {
                                    $driver.ExecuteScript("window.triggerRequests();")
                                    Start-Sleep -Seconds 3
                                    
                                    $capturedToken = $driver.ExecuteScript("return window.capturedToken;")
                                    if ($capturedToken) {
                                        $bearerToken = $capturedToken
                                        Write-ConditionalHost "✓ Token captured after triggering" -Color Green
                                    }
                                } catch {}
                            }


                            # 4. Reload if necessary
                            if (-not $bearerToken) {
                                Write-ConditionalHost "🔄 Reloading to trigger authentication..." -Color Cyan
                                try {
                                    $driver.ExecuteScript("window.location.reload();")
                                    Start-Sleep -Seconds 4
                                    $driver.ExecuteScript($interceptScript)
                                    Start-Sleep -Seconds 2
                                    
                                    $reloadToken = $driver.ExecuteScript("return window.capturedToken;")
                                    if ($reloadToken) {
                                        $bearerToken = $reloadToken
                                        Write-ConditionalHost "✓ Token captured after reload" -Color Green
                                    }
                                } catch {}
                            }


                            # 5. Retrieve cookies
                            try {
                                $cookies = $driver.Manage().Cookies.AllCookies
                                foreach ($cookie in $cookies) {
                                    $sessionCookies[$cookie.Name] = $cookie.Value
                                }
                                Write-ConditionalHost "✓ $($cookies.Count) cookies retrieved" -Color Green
                            } catch {}


                            # 6. Manual interaction if no token
                            if (-not $bearerToken) {
                                Write-ConditionalHost "⚠️ Token not found automatically" -Color Yellow
                                Write-ConditionalHost "🖱️ Perform an action in the application (click a menu, a page...)..." -Color Yellow
                                
                                $manualStart = Get-Date
                                while (-not $bearerToken -and ((Get-Date) - $manualStart).TotalSeconds -lt $MaxInteractionWait) {
                                    Start-Sleep -Seconds 2
                                    try {
                                        $manualToken = $driver.ExecuteScript("return window.capturedToken;")
                                        if ($manualToken) {
                                            $bearerToken = $manualToken
                                            Write-ConditionalHost "✓ Token captured after interaction!" -Color Green
                                            break
                                        }
                                    } catch {
                                        # Check if the window is still open
                                        if ($_.Exception.Message -match "no such window|invalid session|chrome not reachable") {
                                            Write-ConditionalHost "❌ Browser closed" -Color Red
                                            return $null
                                        }
                                        break
                                    }
                                }
                            }
                            
                            break
                        }
                    } catch {
                        if ($_.Exception.Message -match "no such window|invalid session|chrome not reachable") {
                            Write-ConditionalHost "❌ Connection closed" -Color Red
                            return $null
                        }
                    }
                }
            }
            
            $elapsed = (Get-Date) - $startTime
        } while (-not $authenticated -and $elapsed.TotalSeconds -lt $TimeoutSeconds)
        
        if (-not $authenticated) {
            throw "Timeout - Authentication was not detected within $TimeoutSeconds seconds"
        }
        
        # Build the session
        $cookieHeader = ""
        if ($sessionCookies.Count -gt 0) {
            $cookieHeader = ($sessionCookies.GetEnumerator() | ForEach-Object { "$($_.Key)=$($_.Value)" }) -join "; "
        }
        
        $currentUserAgent = "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36"
        $currentUrl = $Url
        
        try {
            $currentUserAgent = $driver.ExecuteScript("return navigator.userAgent;")
            $currentUrl = $driver.Url
        } catch {
            # Use default values
        }
        
        $headers = @{
            'User-Agent' = $currentUserAgent
            'Accept' = 'application/json, text/plain, */*'
            'Accept-Language' = 'fr-FR,fr;q=0.9,en;q=0.8'
            'Referer' = $currentUrl
            'Cookie' = $cookieHeader
        }
        
        if ($bearerToken) {
            $headers['Authorization'] = "Bearer $bearerToken"
            Write-ConditionalHost "✅ Bearer Token added to headers" -Color Green
        } else {
            Write-ConditionalHost "⚠️ Bearer Token not found - only cookies are available" -Color Yellow
        }
        
        # Build the WebSession object with cookies
        $webSession = New-Object Microsoft.PowerShell.Commands.WebRequestSession

        # Add all cookies to the WebSession
        if ($sessionCookies -and $sessionCookies.Count -gt 0) {
            try {
                $uri = [System.Uri]$currentUrl
                $domain = $uri.Host
                
                foreach ($cookieEntry in $sessionCookies.GetEnumerator()) {
                    try {
                        # Create a .NET Cookie object
                        $cookie = New-Object System.Net.Cookie($cookieEntry.Key, $cookieEntry.Value, "/", $domain)

                        # Add the cookie to the WebSession
                        $webSession.Cookies.Add($cookie)
                        
                        Write-ConditionalHost "✓ Cookie added to WebSession: $($cookieEntry.Key)" -Color Green
                    } catch {
                        Write-ConditionalHost "⚠️ Error adding cookie $($cookieEntry.Key): $($_.Exception.Message)" -Color Yellow
                    }
                }
                
                Write-ConditionalHost "✓ WebSession created with $($sessionCookies.Count) cookies" -Color Green
            } catch {
                Write-ConditionalHost "⚠️ WebSession creation error: $($_.Exception.Message)" -Color Yellow
                $webSession = $null
            }
        } else {
            Write-ConditionalHost "⚠️ No cookies available for WebSession" -Color Yellow
            $webSession = $null
        }
            $sessionInfo = @{
            'BearerToken' = $bearerToken
            'Cookies' = $sessionCookies
            'CookieHeader' = $cookieHeader
            'Headers' = $headers
            'CurrentUrl' = $currentUrl
            'UserAgent' = $currentUserAgent
            'Authenticated' = $true
            'AuthenticationTime' = Get-Date
            'ApplicationUrl' = $Url
            'ExpectedDomain' = $ExpectedDomain
            'TokenSource' = if ($bearerToken) { 'Detected' } else { 'None' }
            'CookieCount' = $sessionCookies.Count
            'WebSession' = $webSession
        }
        
        Write-ConditionalHost "🎉 Session established successfully!" -Color Green -Level "Essential"
        Write-ConditionalHost "   Application: $Url" -Color Gray
        Write-ConditionalHost "   Cookies: $($sessionInfo.CookieCount)" -Color Gray
        if ($bearerToken) {
            $maskedToken = $bearerToken.Substring(0, [Math]::Min(10, $bearerToken.Length)) + "..."
            Write-ConditionalHost "   Bearer Token: $maskedToken" -Color Cyan
        }
        
        return $sessionInfo
        
    } catch {
        Write-ConditionalHost "❌ Authentication error: $($_.Exception.Message)" -Color Red
        
        if ($driver -and -not $Silent -and -not $VerySilent) {
            try {
                $screenshot = $driver.GetScreenshot()
                $screenshotPath = Join-Path $env:TEMP "selenium_auth_error_$(Get-Date -Format 'yyyyMMdd_HHmmss').png"
                $screenshot.SaveAsFile($screenshotPath)
                Write-Host "📸 Screenshot saved: $screenshotPath" -ForegroundColor Yellow
            } catch {}
        }
        
        return $null
        
    } finally {
        if (-not $KeepBrowserOpen -and $driver) {
            Write-ConditionalHost "🧹 Closing browser..." -Color Gray -Level "Essential"
            Start-Sleep -Seconds 2
            try { $driver.Quit() } catch {}
        }
    }
}
