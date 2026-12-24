# ---------------------------------------------------------------------------
# Property registrations for the Programs module's object views.
# Runs at module load (dot-sourced by Programs.psm1), like _Menu.ps1.
#
# The "InstalledPrograms" view of an ADComputer is content-only (the installed
# programs table, no property block on top), so it registers an -Empty marker:
# registry-driven, no property, no base inheritance. Replaces the legacy
# Get-ADComputer-InstalledPrograms_ObjectProperties function (which returned $null).
#
# Get-InstalledProgram_ObjectProperties stays a legacy function: it builds its
# descriptors dynamically from the object, so it cannot be a static registration.
# ---------------------------------------------------------------------------

Register-CLIObjectProperty -Type "ADComputer" -Function "InstalledPrograms" `
    -Name "ADComputer.InstalledPrograms.None" -Empty
