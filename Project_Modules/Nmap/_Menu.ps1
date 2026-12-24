# ---------------------------------------------------------------------------
# Menu registration for the Nmap module.
#   - "Nmap" pivot buttons on Network / IPAddress / IPRange (open the Nmap view).
#   - The Nmap scan menu itself (function-scoped: any object viewed as "Nmap").
# Not loading Nmap removes the pivots and the scan menu.
# ---------------------------------------------------------------------------

# --- Pivots to the Nmap view ---
Register-CLIMenuButton -Type "Network" -Function "" -MenuRow "Scan" `
    -Name "Network.Scan.Nmap" -Text "Nmap" -Underline 0 -Keyboard "N" `
    -Object { Show-CLIDialogObject $args[0] "Nmap" }
Register-CLIMenuButton -Type "IPRange" -Function "" -MenuRow "Scan" `
    -Name "IPRange.Scan.Nmap" -Text "Nmap" -Underline 0 -Keyboard "N" `
    -Object { Show-CLIDialogObject $args[0] "Nmap" }
Register-CLIMenuButton -Type "IPAddress" -Function "" -MenuRow "External Tools" `
    -Name "IPAddress.ExternalTools.Nmap" -Text "&Nmap" `
    -Object { Show-CLIDialogObject $args[0] "Nmap" }

# --- Nmap scan menu (shown for any object viewed with the "Nmap" function) ---
Register-CLIMenuButton -Type "*" -Function "Nmap" -MenuRow "nmap - intense scan" `
    -Name "Nmap.Intense.Scan" -Text "Scan" -Object { Invoke-Nmap_GUI $args[0].ToString() -IntenseScan }
Register-CLIMenuButton -Type "*" -Function "Nmap" -MenuRow "nmap - intense scan" `
    -Name "Nmap.Intense.PlusUDP" -Text "Scan plus UDP" -Object { Invoke-Nmap_GUI $args[0].ToString() -IntenseScanPlusUDP }
Register-CLIMenuButton -Type "*" -Function "Nmap" -MenuRow "nmap - intense scan" `
    -Name "Nmap.Intense.AllTCP" -Text "All TCP ports" -Object { Invoke-Nmap_GUI $args[0].ToString() -InstenseScanAllTCP }
Register-CLIMenuButton -Type "*" -Function "Nmap" -MenuRow "nmap - intense scan" `
    -Name "Nmap.Intense.NoPing" -Text "No ping" -Object { Invoke-Nmap_GUI $args[0].ToString() -IntenseScanNoPing }

Register-CLIMenuButton -Type "*" -Function "Nmap" -MenuRow "nmap - quick scan" `
    -Name "Nmap.Quick.Scan" -Text "Scan" -Object { Invoke-Nmap_GUI $args[0].ToString() -QuickScan }
Register-CLIMenuButton -Type "*" -Function "Nmap" -MenuRow "nmap - quick scan" `
    -Name "Nmap.Quick.Plus" -Text "Scan plus" -Object { Invoke-Nmap_GUI $args[0].ToString() -QuickScanPlus }
Register-CLIMenuButton -Type "*" -Function "Nmap" -MenuRow "nmap - quick scan" `
    -Name "Nmap.Quick.Traceroute" -Text "traceroute" -Object { Invoke-Nmap_GUI $args[0].ToString() -QuickTraceroute }

Register-CLIMenuButton -Type "*" -Function "Nmap" -MenuRow "nmap - other scan" `
    -Name "Nmap.Other.Ping" -Text "Ping Scan" -Object { Invoke-Nmap_GUI $args[0].ToString() -PingScan }
Register-CLIMenuButton -Type "*" -Function "Nmap" -MenuRow "nmap - other scan" `
    -Name "Nmap.Other.Regular" -Text "Regular Scan" -Object { Invoke-Nmap_GUI $args[0].ToString() -RegularScan }
Register-CLIMenuButton -Type "*" -Function "Nmap" -MenuRow "nmap - other scan" `
    -Name "Nmap.Other.Slow" -Text "Slow comprehensive scan" -Object { Invoke-Nmap_GUI $args[0].ToString() -SlowComprehensiveScan }
