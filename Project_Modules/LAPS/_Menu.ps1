# ---------------------------------------------------------------------------
# Menu registration for the LAPS module.
#   - "LAPS" row on the ADComputer menu (Show LAPS Password).
#   - The ADComputerLAPS object's own menu (change expiration / copy to clipboard).
# ---------------------------------------------------------------------------

# --- ADComputer ---
Register-CLIMenuButton -Type "ADComputer" -Function "" -MenuRow "LAPS" `
    -Name "ADComputer.LAPS.ShowPassword" -Text "Show &LAPS Password" `
    -Object { Show-CLIDialogObject $args[0] "LAPS" }

# --- ADComputerLAPS own menu ---
# "LAPS" view only (the view opened by "Show LAPS Password"); these act on the
# current password and must not appear inside the "Password History" view.
Register-CLIMenuButton -Type "ADComputerLAPS" -Function "LAPS" -MenuRow "Change expiration" `
    -Name "ADComputerLAPS.Expiration.10m" -Text "Now + 10m" -Object { Set-LAPSPasswordExpiration_GUI $args[0] -TenMinutes }
Register-CLIMenuButton -Type "ADComputerLAPS" -Function "LAPS" -MenuRow "Change expiration" `
    -Name "ADComputerLAPS.Expiration.1h" -Text "Now + 1h" -Object { Set-LAPSPasswordExpiration_GUI $args[0] -OneHour }
Register-CLIMenuButton -Type "ADComputerLAPS" -Function "LAPS" -MenuRow "Change expiration" `
    -Name "ADComputerLAPS.Expiration.4h" -Text "Now + 4h" -Object { Set-LAPSPasswordExpiration_GUI $args[0] -FourHours }
Register-CLIMenuButton -Type "ADComputerLAPS" -Function "LAPS" -MenuRow "Change expiration" `
    -Name "ADComputerLAPS.Expiration.1d" -Text "Now + 1d" -Object { Set-LAPSPasswordExpiration_GUI $args[0] -OneDay }

Register-CLIMenuButton -Type "ADComputerLAPS" -Function "LAPS" -MenuRow "Send to Clipboard" `
    -Name "ADComputerLAPS.Clipboard.Password" -Text "Password" -Object {
        $args[0]."Password" | Set-Clipboard
        Show-ShortMessage -Message "Password copied to clipboard successfully" -MessageColor Green
    }
Register-CLIMenuButton -Type "ADComputerLAPS" -Function "LAPS" -MenuRow "Send to Clipboard" `
    -Name "ADComputerLAPS.Clipboard.Expiration" -Text "Expiration date" -Object {
        $args[0]."Password Expiration" | Set-Clipboard
        Show-ShortMessage -Message "Expiration date copied to clipboard successfully" -MessageColor Green
    }

# Shown only when decrypted history is present on the object (LAPS view only).
Register-CLIMenuButton -Type "ADComputerLAPS" -Function "LAPS" -MenuRow "History" `
    -Name "ADComputerLAPS.History.Show" -Text "Password &history" `
    -Filter { [bool]$args[0]."Password History" } `
    -Object { Show-CLIDialogObject $args[0] "Password History" }
