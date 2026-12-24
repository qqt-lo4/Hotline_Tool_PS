# ---------------------------------------------------------------------------
# Menu registration for the RemoteConnection module.
#   - "Remote admin" row on ADComputer and IPAddress (RDP / Putty / PAExec / PS).
#   - "Putty" entry in the IMC device location menu.
# Not loading RemoteConnection removes these remote-access buttons.
# ---------------------------------------------------------------------------

# --- ADComputer (Remote admin) ---
Register-CLIMenuButton -Type "ADComputer" -Function "" -MenuRow "Remote admin" `
    -Name "ADComputer.RemoteAdmin.RDP" -Text "Remote Desktop" -Object { Show-MSTSCProjectMenu $args[0].name }
Register-CLIMenuButton -Type "ADComputer" -Function "" -MenuRow "Remote admin" `
    -Name "ADComputer.RemoteAdmin.Putty" -Text "Putty" -Object { Show-PuttyProjectMenu $args[0].name }
Register-CLIMenuButton -Type "ADComputer" -Function "" -MenuRow "Remote admin" `
    -Name "ADComputer.RemoteAdmin.PAExec" -Text "PAExec" -Object { Show-PAExecProjectMenu $args[0].name }
Register-CLIMenuButton -Type "ADComputer" -Function "" -MenuRow "Remote admin" `
    -Name "ADComputer.RemoteAdmin.Powershell" -Text "Powershell" -Object { Show-PowershellProjectMenu $args[0].name }

# --- IPAddress (Remote admin) ---
Register-CLIMenuButton -Type "IPAddress" -Function "" -MenuRow "Remote admin" `
    -Name "IPAddress.RemoteAdmin.RDP" -Text "Remote Desktop" -Object { Show-MSTSCProjectMenu $args[0].ToString() }
Register-CLIMenuButton -Type "IPAddress" -Function "" -MenuRow "Remote admin" `
    -Name "IPAddress.RemoteAdmin.Putty" -Text "Putty" -Object { Show-PuttyProjectMenu $args[0].ToString() }
Register-CLIMenuButton -Type "IPAddress" -Function "" -MenuRow "Remote admin" `
    -Name "IPAddress.RemoteAdmin.PAExec" -Text "PAExec" -Object { Show-PAExecProjectMenu $args[0].ToString() }
Register-CLIMenuButton -Type "IPAddress" -Function "" -MenuRow "Remote admin" `
    -Name "IPAddress.RemoteAdmin.Powershell" -Text "Powershell" -Object { Show-PowershellProjectMenu $args[0].ToString() }

# --- IMC device location (External Tools) ---
Register-CLIMenuButton -Type "IMCDeviceLocation" -Function "*" -MenuRow "External Tools" `
    -Name "IMCDeviceLocation.ExternalTools.Putty" -Text "&Putty" -Object { Show-PuttyProjectMenu $args[0].ToString() }
