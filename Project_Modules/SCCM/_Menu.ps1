# ---------------------------------------------------------------------------
# Menu registration for the SCCM module.
# Contributes the "SCCM" rows to the ADComputer and ADUser menus. Not loading
# SCCM (or disabling it in the config) removes these rows entirely.
# ---------------------------------------------------------------------------

# --- ADComputer ---
Register-CLIMenuButton -Type "ADComputer" -Function "" -MenuRow "SCCM" `
    -Name "ADComputer.SCCM.RemoteControl" -Text "Run SCCM &Remote Control" `
    -Object { Invoke-SCCMRemoteControl_GUI $args[0] }

Register-CLIMenuButton -Type "ADComputer" -Function "" -MenuRow "SCCM" `
    -Name "ADComputer.SCCM.PrimaryUser" -Text "Go to primary &user" `
    -Object { Show-CLIDialogObject $args[0] "SCCM Primary User" }

# --- ADUser (base + LogonInfo + AllInfo views) ---
Register-CLIMenuButton -Type "ADUser" -Function @("", "LogonInfo", "AllInfo") -MenuRow "SCCM" `
    -Name "ADUser.SCCM.PrimaryDevices" -Text "Display primary &devices" `
    -Object { Show-CLIDialogObject $args[0] "SCCM Primary Device" }
