# ---------------------------------------------------------------------------
# Menu registration for the CheckPointEPSOnPrem module.
#   - "Check Point" pivot to the EPS record (Computer token, Find Endpoint in).
#   - The CheckPointEPSOnPrem object's own menu (all views).
# ---------------------------------------------------------------------------

# --- Pivot to the Check Point EPS view ---
Register-CLIMenuButton -Type "Computer" -Function "" -MenuRow "Find Endpoint in" `
    -Name "Computer.FindIn.CheckPoint" -Text "Check Poin&t EPM On-Prem" -Order 20 `
    -Filter { ($args[0].PSTypeNames -replace ' ', '') -notcontains "CheckPointEPSOnPrem" } `
    -Object { Show-CLIDialogObject $args[0] "CheckPoint EPS OnPrem" }

# --- CheckPointEPSOnPrem own menu ---
Register-CLIMenuButton -Type "CheckPointEPSOnPrem" -Function "*" -MenuRow "Display" `
    -Name "CheckPointEPSOnPrem.Display.BasicInfo" -Text "Basic info" -Underline 6 -Keyboard "I" `
    -Object { Show-CLIDialogObject $args[0] }
Register-CLIMenuButton -Type "CheckPointEPSOnPrem" -Function "*" -MenuRow "Display" `
    -Name "CheckPointEPSOnPrem.Display.AllInfo" -Text "All info" `
    -Object { Show-CLIDialogObject $args[0] "AllInfo" }
Register-CLIMenuButton -Type "CheckPointEPSOnPrem" -Function "*" -MenuRow "Display" `
    -Name "CheckPointEPSOnPrem.Display.Policies" -Text "Policies" `
    -Object { Show-CLIDialogObject $args[0] "Policies" }
