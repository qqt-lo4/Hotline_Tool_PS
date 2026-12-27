# ---------------------------------------------------------------------------
# Menu registration for the SCCMPrimaryUser module.
# Contributes the primary user / primary devices buttons, read from the SCCM
# API, to the "SCCM" rows of the ADComputer and ADUser menus. The Remote
# Control button of the same row comes from the SCCMRemoteControl module.
# ---------------------------------------------------------------------------

# --- ADComputer ---
Register-CLIMenuButton -Type "ADComputer" -Function "" -MenuRow "SCCM" -Order 20 `
    -Name "ADComputer.SCCM.PrimaryUser" -Text "Go to primary &user" `
    -Object { Show-CLIDialogObject $args[0] "SCCM Primary User" }

# --- ADUser (base + LogonInfo + AllInfo views) ---
Register-CLIMenuButton -Type "ADUser" -Function @("", "LogonInfo", "AllInfo") -MenuRow "SCCM" `
    -Name "ADUser.SCCM.PrimaryDevices" -Text "Display primary &devices" `
    -Object { Show-CLIDialogObject $args[0] "SCCM Primary Device" }
