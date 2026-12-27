# ---------------------------------------------------------------------------
# Menu registration for the ADPrimaryUser module.
# Primary users / primary computers stored in Active Directory: the user's
# msDS-PrimaryComputer attribute and its msDS-isPrimaryComputerFor back-link on
# the computer. Read with the operator's account, changed with the ADRW account.
# ---------------------------------------------------------------------------

# --- ADComputer: open the primary users view ---
Register-CLIMenuButton -Type "ADComputer" -Function "" -MenuRow "AD primary users" `
    -Name "ADComputer.ADPrimaryUser.Display" -Text "Display AD primary users" `
    -Object { Show-CLIDialogObject $args[0] "AD Primary User" }

# --- ADComputer - AD Primary User view ---
Register-CLIMenuButton -Type "ADComputer" -Function "ADPrimaryUser" -MenuRow "AD primary users" `
    -Name "ADComputer.ADPrimaryUser.Add" -Text "A&dd" -Keyboard "A" `
    -Object { Add-ADComputerPrimaryUser_GUI $args[0] }
Register-CLIMenuButton -Type "ADComputer" -Function "ADPrimaryUser" -MenuRow "AD primary users" `
    -Name "ADComputer.ADPrimaryUser.Remove" -Text "&Remove" -Keyboard "R" `
    -Object { Remove-ADComputerPrimaryUser_GUI $args[0] }

# --- ADUser (base + LogonInfo + AllInfo views): open the primary devices view ---
Register-CLIMenuButton -Type "ADUser" -Function @("", "LogonInfo", "AllInfo") -MenuRow "AD primary devices" `
    -Name "ADUser.ADPrimaryDevice.Display" -Text "Display AD primary devices" `
    -Object { Show-CLIDialogObject $args[0] "AD Primary Device" }

# --- ADUser - AD Primary Device view ---
Register-CLIMenuButton -Type "ADUser" -Function "ADPrimaryDevice" -MenuRow "AD primary devices" `
    -Name "ADUser.ADPrimaryDevice.Add" -Text "A&dd" -Keyboard "A" `
    -Object { Add-ADUserPrimaryDevice_GUI $args[0] }
Register-CLIMenuButton -Type "ADUser" -Function "ADPrimaryDevice" -MenuRow "AD primary devices" `
    -Name "ADUser.ADPrimaryDevice.Remove" -Text "&Remove" -Keyboard "R" `
    -Object { Remove-ADUserPrimaryDevice_GUI $args[0] }
