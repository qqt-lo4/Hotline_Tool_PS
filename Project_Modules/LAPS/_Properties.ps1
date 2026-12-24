# ---------------------------------------------------------------------------
# Property registrations for the LAPS module's object views.
# Runs at module load (dot-sourced by LAPS.psm1), like _Menu.ps1.
# ---------------------------------------------------------------------------

# --- LAPS Historical Password (a drilled-in history entry; base view) ---
Register-CLIObjectProperty -Type "LAPSHistoricalPassword" -Function "" `
    -Name "LAPSHistoricalPassword.Account" -Header "Account" `
    -Expression { $_.Account } -HideIfEmpty
Register-CLIObjectProperty -Type "LAPSHistoricalPassword" -Function "" `
    -Name "LAPSHistoricalPassword.Password" -Header "Password" `
    -Expression { $_.Password } -HideIfEmpty
Register-CLIObjectProperty -Type "LAPSHistoricalPassword" -Function "" `
    -Name "LAPSHistoricalPassword.PasswordSetTime" -Header "Password Set Time" `
    -Expression { $_."Password Set Time".ToLocalTime() } -HideIfEmpty
# Resolved decryptor, or its SID when the name could not be resolved.
Register-CLIObjectProperty -Type "LAPSHistoricalPassword" -Function "" `
    -Name "LAPSHistoricalPassword.AuthorizedDecryptor" -Header "Authorized Decryptor" `
    -Expression { if ($_."Authorized Decryptor") { $_."Authorized Decryptor" } else { $_."Authorized Decryptor SID" } } -HideIfEmpty

# --- ADComputerLAPS (base view) ---
# Local variables used by the Path Expression's Pattern option.
$sDNRegex = "((?<attrib>(E|CN|OU|DC)=)(?<val>[^,:=/]+)(?<comma>,))+((?<attrib>(E|CN|OU|DC)=)(?<val>[^,:=/]+))"
$sPathRegex = "(?<protocol>[a-zA-Z]+://)?(?<server>[a-zA-Z_.0-6:-]+/)?" + $sDNRegex
Register-CLIObjectProperty -Type "ADComputerLAPS" -Function "" `
    -Name "ADComputerLAPS.Path" -Header "Path" `
    -Expression { $_.Computer.adspath } `
    -Options @{ Pattern = $sPathRegex ; ColorGroups = @("val") ; AllMatches = $true }
Register-CLIObjectProperty -Type "ADComputerLAPS" -Function "" `
    -Name "ADComputerLAPS.Name" -Header "Name" `
    -Expression { $_.Computer.name }
Register-CLIObjectProperty -Type "ADComputerLAPS" -Function "" `
    -Name "ADComputerLAPS.Account" -Header "Account" `
    -Expression { $_.Account } -HideIfEmpty
Register-CLIObjectProperty -Type "ADComputerLAPS" -Function "" `
    -Name "ADComputerLAPS.Password" -Header "Password" `
    -Expression { $_.Password } -HideIfEmpty
Register-CLIObjectProperty -Type "ADComputerLAPS" -Function "" `
    -Name "ADComputerLAPS.PasswordSetTime" -Header "Password Set Time" `
    -Expression { $_."Password Set Time".ToLocalTime() } -HideIfEmpty
Register-CLIObjectProperty -Type "ADComputerLAPS" -Function "" `
    -Name "ADComputerLAPS.PasswordExpiration" -Header "Password Expiration" `
    -Expression { $_."Password Expiration".ToLocalTime() }
Register-CLIObjectProperty -Type "ADComputerLAPS" -Function "" `
    -Name "ADComputerLAPS.AuthorizedDecryptor" -Header "Authorized Decryptor" `
    -Expression { $_."Authorized Decryptor" } -HideIfEmpty

# --- ADComputerLAPS (PasswordHistory view) ---
# History view: keep only the machine identification on top; the current
# password fields belong to the "LAPS" view, not here.
$sDNRegex = "((?<attrib>(E|CN|OU|DC)=)(?<val>[^,:=/]+)(?<comma>,))+((?<attrib>(E|CN|OU|DC)=)(?<val>[^,:=/]+))"
$sPathRegex = "(?<protocol>[a-zA-Z]+://)?(?<server>[a-zA-Z_.0-6:-]+/)?" + $sDNRegex
Register-CLIObjectProperty -Type "ADComputerLAPS" -Function "PasswordHistory" `
    -Name "ADComputerLAPS.PasswordHistory.Path" -Header "Path" `
    -Expression { $_.Computer.adspath } `
    -Options @{ Pattern = $sPathRegex ; ColorGroups = @("val") ; AllMatches = $true }
