function Get-ADRW_RequiredConnectionInfo {
    # AD write operations only need a credential (an account allowed to modify
    # AD objects); there is no server/port. Consumed by Get-ConnectionInfo when
    # an AD *_GUI function requests "ADRW".
    return @{
        Credential = $true
    }
}
