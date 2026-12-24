# ---------------------------------------------------------------------------
# Menu registration for the Sessions module.
# Contributes session-related buttons across types:
#   - ADComputer "Opened sessions" (Windows tools)
#   - ADUserLockedOutEvents "Try session close" (Event)
#   - ComputerSession "Try Log Off" (Session)
# ---------------------------------------------------------------------------

Register-CLIMenuButton -Type "ADComputer" -Function "" -MenuRow "Windows tools" `
    -Name "ADComputer.WindowsTools.OpenedSessions" -Text "Opened &sessions" `
    -Object { Show-CLIDialogObject $args[0] "Opened sessions" }

Register-CLIMenuButton -Type "ADUserLockedOutEvents" -Function "" -MenuRow "Event" `
    -Name "ADUserLockedOutEvents.TrySessionClose" -Text "&Try session close" -Keyboard "T" `
    -Object { Logoff-LockedOutUser_GUI $args[0] }

Register-CLIMenuButton -Type "ComputerSession" -Function "" -MenuRow "Session" `
    -Name "ComputerSession.TryLogOff" -Text "Try &Log Off" -Keyboard "L" `
    -Object { Logoff-ComputerSession_GUI $args[0] }
