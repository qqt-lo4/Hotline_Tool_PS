# ---------------------------------------------------------------------------
# Menu registration for the Network module.
#   - ADComputer "Ping" (Windows tools) and "IP" (Find Endpoint in, Computer token).
#   - Network "Change mask".
#   - IPAddress "Ping" / "Run C$" (Windows tools) and "Whois" (Find).
# ---------------------------------------------------------------------------

# --- ADComputer ---
Register-CLIMenuButton -Type "ADComputer" -Function "" -MenuRow "Windows tools" `
    -Name "ADComputer.WindowsTools.Ping" -Text "Ping" `
    -Object { Invoke-Ping_GUI $args[0] }

Register-CLIMenuButton -Type "Computer" -Function "" -MenuRow "Find Endpoint in" `
    -Name "Computer.FindIn.IP" -Text "&IP" -Order 30 `
    -Object { GoTo-IPAddress_GUI $args[0] }

# --- Network ---
Register-CLIMenuButton -Type "Network" -Function "" -MenuRow "Other" `
    -Name "Network.Other.ChangeMask" -Text "Change mask" -Underline 7 -Keyboard "M" `
    -Object { Show-CLIDialogObject $args[0] "Change Mask" }

# --- IPAddress ---
Register-CLIMenuButton -Type "IPAddress" -Function "" -MenuRow "Windows tools" `
    -Name "IPAddress.WindowsTools.Ping" -Text "&Ping" `
    -Object { Invoke-Ping_GUI $args[0].ToString() }
Register-CLIMenuButton -Type "IPAddress" -Function "" -MenuRow "Windows tools" `
    -Name "IPAddress.WindowsTools.RunC" -Text "Run \\Computer\&C$" `
    -Object { Invoke-RemoteC $args[0].ToString() }

Register-CLIMenuButton -Type "IPAddress" -Function "" -MenuRow "Find" `
    -Name "IPAddress.Find.Whois" -Text "&Whois" -Order 20 `
    -Object {
        $sIP = $args[0].ToString()
        $oRDAPResponse = Invoke-RDAPQuery -Query $sIP
        Show-CLIDialogObject $oRDAPResponse
    }
