function Get-ADRW_RequiredConnectionInfo {
    # AD write operations only need a credential (an account allowed to modify
    # AD objects); there is no server/port. Consumed by Get-ConnectionInfo when
    # a *_GUI function requests "ADRW". Lives in Base (always loaded) because
    # several modules write to AD (AD, ADPrimaryUser) and none may depend on
    # another project module.
    return @{
        Credential = $true
    }
}
