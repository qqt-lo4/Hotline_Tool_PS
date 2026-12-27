# ---------------------------------------------------------------------------
# Property registrations for the SCCMPrimaryUser module's object views.
# Runs at module load (dot-sourced by SCCMPrimaryUser.psm1), like _Menu.ps1.
#
# Both SCCM views are content-only (a table, no property block on top), so they
# register an -Empty marker: the view is registry-driven, shows no property and
# does not inherit the type's base property block. Replaces the legacy
# Get-ADComputer-SCCMPrimaryUser_ObjectProperties / Get-ADUser-SCCMPrimaryDevice_ObjectProperties
# functions (which returned $null).
# ---------------------------------------------------------------------------

Register-CLIObjectProperty -Type "ADComputer" -Function "SCCMPrimaryUser" `
    -Name "ADComputer.SCCMPrimaryUser.None" -Empty
Register-CLIObjectProperty -Type "ADUser" -Function "SCCMPrimaryDevice" `
    -Name "ADUser.SCCMPrimaryDevice.None" -Empty
