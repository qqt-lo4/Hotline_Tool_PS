# ---------------------------------------------------------------------------
# Property registrations for the IMC module's object views.
# Runs at module load (dot-sourced by the module), like _Menu.ps1.
# ---------------------------------------------------------------------------

# --- IMCDeviceLocation (base view) ---
Register-CLIObjectProperty -Type "IMCDeviceLocation" -Function "" `
    -Name "IMCDeviceLocation.Switch" -Header "Switch" `
    -Expression { $_.Switch + " ($($_.ConnectedOnDevice.label))" }
Register-CLIObjectProperty -Type "IMCDeviceLocation" -Function "" `
    -Name "IMCDeviceLocation.Port" -Header "Port" `
    -Expression { $_.Port }
Register-CLIObjectProperty -Type "IMCDeviceLocation" -Function "" `
    -Name "IMCDeviceLocation.VlanOnPort" -Header "Vlan on port" `
    -Expression { $_.PortVlan.vlanId + " ($($_.PortVlan.vlanName))" }
# Shown only when the connected port has an ifAlias (was a conditional append).
Register-CLIObjectProperty -Type "IMCDeviceLocation" -Function "" `
    -Name "IMCDeviceLocation.PortDescription" -Header "Port description" `
    -Expression { $_.PortDescription } `
    -Filter { [bool]$args[0].ConnectedOnPort.ifAlias }
