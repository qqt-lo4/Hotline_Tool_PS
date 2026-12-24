# ---------------------------------------------------------------------------
# Property registrations for the Sessions module's object views.
# Runs at module load (dot-sourced by the module), like _Menu.ps1.
# ---------------------------------------------------------------------------

# --- ComputerSession (base view) ---
Register-CLIObjectProperty -Type "ComputerSession" -Function "" `
    -Name "ComputerSession.SessionId" -Header "Session Id" `
    -Expression { $_.SessionId }
Register-CLIObjectProperty -Type "ComputerSession" -Function "" `
    -Name "ComputerSession.SessionName" -Header "Session Name" `
    -Expression { $_.SessionName }
Register-CLIObjectProperty -Type "ComputerSession" -Function "" `
    -Name "ComputerSession.State" -Header "State" `
    -Expression { $_.State }
Register-CLIObjectProperty -Type "ComputerSession" -Function "" `
    -Name "ComputerSession.UserName" -Header "User Name" `
    -Expression { $_.UserName }
Register-CLIObjectProperty -Type "ComputerSession" -Function "" `
    -Name "ComputerSession.DomainName" -Header "Domain Name" `
    -Expression { $_.DomainName }
Register-CLIObjectProperty -Type "ComputerSession" -Function "" `
    -Name "ComputerSession.ClientName" -Header "Client Name" `
    -Expression { $_.ClientInfo.ClientName }
Register-CLIObjectProperty -Type "ComputerSession" -Function "" `
    -Name "ComputerSession.IP" -Header "IP" `
    -Expression { $_.IP }
Register-CLIObjectProperty -Type "ComputerSession" -Function "" `
    -Name "ComputerSession.LogonTime" -Header "LogonTime" `
    -Expression { $_.SessionInfoEx.LogonTime }
Register-CLIObjectProperty -Type "ComputerSession" -Function "" `
    -Name "ComputerSession.ConnectTime" -Header "ConnectTime" `
    -Expression { $_.SessionInfoEx.ConnectTime }
Register-CLIObjectProperty -Type "ComputerSession" -Function "" `
    -Name "ComputerSession.DisconnectTime" -Header "DisconnectTime" `
    -Expression { $_.SessionInfoEx.DisconnectTime }
Register-CLIObjectProperty -Type "ComputerSession" -Function "" `
    -Name "ComputerSession.LastInputTime" -Header "LastInputTime" `
    -Expression { $_.SessionInfoEx.LastInputTime }
Register-CLIObjectProperty -Type "ComputerSession" -Function "" `
    -Name "ComputerSession.CurrentTime" -Header "CurrentTime" `
    -Expression { $_.SessionInfoEx.CurrentTime }
