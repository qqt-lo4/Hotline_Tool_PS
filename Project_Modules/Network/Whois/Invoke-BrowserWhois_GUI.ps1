function Invoke-BrowserWhois_GUI {
    Param(
        [Parameter()]
        [string]$Target
    )
    Show-ShortMessage "Running Whois $Target in a browser" -NoPause
    Invoke-BrowserWhois $Target
}
