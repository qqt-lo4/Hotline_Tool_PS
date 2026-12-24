# ---------------------------------------------------------------------------
# Menu registration for the IMC module.
#   - "IMC" pivot to the device location from Computer / IPAddress / MACAddress.
#   - The IMCDeviceLocation object's own menu ("Change Vlan").
# (The IMC menu's "Putty" button is registered by the RemoteConnection module.)
# ---------------------------------------------------------------------------

# --- Pivots to the IMC device location view ---
Register-CLIMenuButton -Type "Computer" -Function "" -MenuRow "Find Endpoint in" `
    -Name "Computer.FindIn.IMC" -Text "IMC" -Order 40 `
    -Filter { ($args[0].PSTypeNames -replace ' ', '') -notcontains "IMCDeviceLocation" } `
    -Object { Show-CLIDialogObject $args[0] "IMC Device Location" }

Register-CLIMenuButton -Type "IPAddress" -Function "" -MenuRow "Find" `
    -Name "IPAddress.Find.IMC" -Text "&IMC" -Order 30 `
    -Object { Show-CLIDialogObject $args[0] "IMC Device Location" }
Register-CLIMenuButton -Type "MACAddress" -Function "" -MenuRow "Find" `
    -Name "MACAddress.Find.IMC" -Text "&IMC" `
    -Object { Show-CLIDialogObject $args[0] "IMC Device Location" }

# --- IMCDeviceLocation own menu ---
Register-CLIMenuButton -Type "IMCDeviceLocation" -Function "*" -MenuRow "IMC" `
    -Name "IMCDeviceLocation.IMC.ChangeVlan" -Text "&Change Vlan" `
    -Object { Show-CLIDialogObject $args[0] "Change Vlan" }
