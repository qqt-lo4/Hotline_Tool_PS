# ---------------------------------------------------------------------------
# Property registrations for the ADPrimaryUser module's object views.
# Both views are content-only (a table, no property block on top): an -Empty
# marker keeps them from inheriting the type's base property block.
# ---------------------------------------------------------------------------

Register-CLIObjectProperty -Type "ADComputer" -Function "ADPrimaryUser" `
    -Name "ADComputer.ADPrimaryUser.None" -Empty
Register-CLIObjectProperty -Type "ADUser" -Function "ADPrimaryDevice" `
    -Name "ADUser.ADPrimaryDevice.None" -Empty
