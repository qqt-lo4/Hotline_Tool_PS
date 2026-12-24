# ---------------------------------------------------------------------------
# Menu registration for the Programs module.
# Contributes "Installed programs" to the ADComputer "Windows tools" row.
# ---------------------------------------------------------------------------

Register-CLIMenuButton -Type "ADComputer" -Function "" -MenuRow "Windows tools" `
    -Name "ADComputer.WindowsTools.InstalledPrograms" -Text "Installed &programs" `
    -Object { Show-CLIDialogObject $args[0] "Installed Programs" }
