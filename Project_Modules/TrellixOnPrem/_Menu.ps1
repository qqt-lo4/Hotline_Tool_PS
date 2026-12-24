# ---------------------------------------------------------------------------
# Menu registration for the TrellixOnPrem module.
#   - "Trellix" pivot to the ePO record from Computer / Network / IPAddress / IPRange.
#   - The EPOSystem object's own menu (all its views).
# Not loading TrellixOnPrem removes all of these.
# ---------------------------------------------------------------------------

# --- Pivots to the Trellix/ePO view ---
Register-CLIMenuButton -Type "Computer" -Function "" -MenuRow "Find Endpoint in" `
    -Name "Computer.FindIn.Trellix" -Text "Trellix eP&O On-Prem" -Order 10 `
    -Filter { ($args[0].PSTypeNames -replace ' ', '') -notcontains "EPOSystem" } `
    -Object { Show-CLIDialogObject $args[0] "EPOSystem" }

Register-CLIMenuButton -Type "Network" -Function "" -MenuRow "Find" `
    -Name "Network.Find.Trellix" -Text "Trellix On-Prem" -Underline 0 -Keyboard "T" `
    -Object { Show-CLIDialogObject $args[0] "TrellixOnPrem" }
Register-CLIMenuButton -Type "IPRange" -Function "" -MenuRow "Find" `
    -Name "IPRange.Find.Trellix" -Text "Trellix On-Prem" -Underline 0 -Keyboard "T" `
    -Object { Show-CLIDialogObject $args[0] "TrellixOnPrem" }
Register-CLIMenuButton -Type "IPAddress" -Function "" -MenuRow "Find" `
    -Name "IPAddress.Find.Trellix" -Text "&Trellix On-Prem" -Order 10 `
    -Object { Show-CLIDialogObject $args[0] "TrellixOnPrem" }

# --- EPOSystem own menu (all views) ---
Register-CLIMenuButton -Type "EPOSystem" -Function "*" -MenuRow "Display" `
    -Name "EPOSystem.Display.SystemInfo" -Text "System info" -Object { Show-CLIDialogObject $args[0] "EPOSystem" }
Register-CLIMenuButton -Type "EPOSystem" -Function "*" -MenuRow "Display" `
    -Name "EPOSystem.Display.ProtectionStatus" -Text "&Protection status" -Object { Show-CLIDialogObject $args[0] "Protection Status" }
Register-CLIMenuButton -Type "EPOSystem" -Function "*" -MenuRow "Display" `
    -Name "EPOSystem.Display.Policies" -Text "P&olicies" -Object { Show-CLIDialogObject $args[0] "Policies" }
Register-CLIMenuButton -Type "EPOSystem" -Function "*" -MenuRow "Display" `
    -Name "EPOSystem.Display.InBrowser" -Text "&System in browser" -Object { Invoke-EPOSystemInBrowser $args[0] }

Register-CLIMenuButton -Type "EPOSystem" -Function "*" -MenuRow "Custom properties" `
    -Name "EPOSystem.CustomProperties.Display" -Text "Display" -Object { Show-CLIDialogObject $args[0] "Custom Properties" }
Register-CLIMenuButton -Type "EPOSystem" -Function "*" -MenuRow "Custom properties" `
    -Name "EPOSystem.CustomProperties.Set" -Text "Set" -Object { Invoke-McAfeeAgentSetCustomProperty_GUI $args[0] }

Register-CLIMenuButton -Type "EPOSystem" -Function "*" -MenuRow "Tasks" `
    -Name "EPOSystem.Tasks.Display" -Text "Display" -Object { Show-CLIDialogObject $args[0] "Tasks" }
Register-CLIMenuButton -Type "EPOSystem" -Function "*" -MenuRow "Tasks" `
    -Name "EPOSystem.Tasks.RunNow" -Text "Run client &task now" -Object { Show-CLIDialogObject $args[0] "Run Client Task Now" }
Register-CLIMenuButton -Type "EPOSystem" -Function "*" -MenuRow "Tasks" `
    -Name "EPOSystem.Tasks.WakeUp" -Text "&Wake Up Agent" -Object { Invoke-EPOAgentWakeUp_GUI $args[0] }
Register-CLIMenuButton -Type "EPOSystem" -Function "*" -MenuRow "Tasks" `
    -Name "EPOSystem.Tasks.ForceComms" -Text "&Force Agent communication" -Object { Invoke-ForceMcAfeeAgentCommunication_GUI $args[0] }

Register-CLIMenuButton -Type "EPOSystem" -Function "*" -MenuRow "Other" `
    -Name "EPOSystem.Other.EditTags" -Text "Edit Ta&gs" -Object { Edit-EPOSystemTags $args[0] }
Register-CLIMenuButton -Type "EPOSystem" -Function "*" -MenuRow "Other" `
    -Name "EPOSystem.Other.GoToOtherInfo" -Text "&Go to IP, Mac and User" -Object { Show-EPOComputerOtherInfo $args[0] }
