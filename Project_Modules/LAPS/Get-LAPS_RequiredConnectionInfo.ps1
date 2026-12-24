function Get-LAPS_RequiredConnectionInfo {
    # LAPS only needs a credential (an account allowed to read the LAPS password);
    # there is no server/port (it queries Active Directory). Consumed by
    # Get-ConnectionInfo when Connect-LAPS_ProjectAPI requests "LAPS".
    return @{
        Credential = $true
    }
}
