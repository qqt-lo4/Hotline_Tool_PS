function Get-ADRW_RequiredConnectionInfo {
    # AD write operations only need a credential (an account allowed to modify
    # AD objects); there is no server/port. Consumed by Get-ConnectionInfo when
    # a *_GUI function requests "ADRW". Modules that write to AD (ADPrimaryUser,
    # ...) declare AD in RequiredProjectModules, so this function is available
    # whenever they are loaded.
    return @{
        Credential = $true
    }
}
