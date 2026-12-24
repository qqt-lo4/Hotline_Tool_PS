# Object-property registrations for CheckPointEPSOnPrem.
# Migrated from Get-CheckPointEPSOnPrem_ObjectProperties.ps1 and
# Get-CheckPointEPSOnPrem-Policies_ObjectProperties.ps1.

# ---- Type "CheckPointEPSOnPrem", view "" (base) ----

Register-CLIObjectProperty -Type "CheckPointEPSOnPrem" -Function "" `
    -Name "CheckPointEPSOnPrem.ComputerIP" -Header "Computer IP" `
    -Expression { $_.computerIP }

Register-CLIObjectProperty -Type "CheckPointEPSOnPrem" -Function "" `
    -Name "CheckPointEPSOnPrem.OS" -Header "OS" `
    -Expression { $_.osName }

Register-CLIObjectProperty -Type "CheckPointEPSOnPrem" -Function "" `
    -Name "CheckPointEPSOnPrem.UserName" -Header "User Name" `
    -Expression { $_.computerUserName }

Register-CLIObjectProperty -Type "CheckPointEPSOnPrem" -Function "" `
    -Name "CheckPointEPSOnPrem.EndpointSecurityVersion" -Header "Endpoint Security Version" `
    -Expression { $_.computerClientVersion }

Register-CLIObjectProperty -Type "CheckPointEPSOnPrem" -Function "" `
    -Name "CheckPointEPSOnPrem.InstalledFeatures" -Header "Installed Features" `
    -Expression { (($_.computerCapabilities.onlyInstalledAndRun + $_.computerCapabilities.onlyInstalled) -join ", ") }

Register-CLIObjectProperty -Type "CheckPointEPSOnPrem" -Function "" `
    -Name "CheckPointEPSOnPrem.InstallationDate" -Header "Installation Date" `
    -Expression { (Convert-EpochDateTime $_.computerDeployTime).ToLocalTime() }

Register-CLIObjectProperty -Type "CheckPointEPSOnPrem" -Function "" `
    -Name "CheckPointEPSOnPrem.LastConnection" -Header "Last connection" `
    -Expression { (Convert-EpochDateTime $_.computerLastConnection).ToLocalTime() }

Register-CLIObjectProperty -Type "CheckPointEPSOnPrem" -Function "" `
    -Name "CheckPointEPSOnPrem.StoppedBlades" -Header "Stopped Blades" `
    -Expression { $_.computerCapabilities.stoppedBlades -join ", " } `
    -Filter { $args[0].computerCapabilities.stoppedBlades } `
    -Options @{ Pattern = "(?<content>[^,]+)" ; ColorGroups = @("content") ; AllMatches = $true }

# ---- Type "CheckPointEPSOnPrem", view "Policies" ----

Register-CLIObjectProperty -Type "CheckPointEPSOnPrem" -Function "Policies" `
    -Name "CheckPointEPSOnPrem.Policies.EndpointSecurityVersion" -Header "Endpoint Security Version" `
    -Expression { $_.computerClientVersion }

Register-CLIObjectProperty -Type "CheckPointEPSOnPrem" -Function "Policies" `
    -Name "CheckPointEPSOnPrem.Policies.InstalledFeatures" -Header "Installed Features" `
    -Expression { (($_.computerCapabilities.onlyInstalledAndRun + $_.computerCapabilities.onlyInstalled) -join ", ") }

Register-CLIObjectProperty -Type "CheckPointEPSOnPrem" -Function "Policies" `
    -Name "CheckPointEPSOnPrem.Policies.LastConnection" -Header "Last connection" `
    -Expression { (Convert-EpochDateTime $_.computerLastConnection).ToLocalTime() }

Register-CLIObjectProperty -Type "CheckPointEPSOnPrem" -Function "Policies" `
    -Name "CheckPointEPSOnPrem.Policies.StoppedBlades" -Header "Stopped Blades" `
    -Expression { $_.computerCapabilities.stoppedBlades -join ", " } `
    -Filter { $args[0].computerCapabilities.stoppedBlades } `
    -Options @{ Pattern = "(?<content>[^,]+)" ; ColorGroups = @("content") ; AllMatches = $true }
