function Get-SCCM_RequiredConnectionInfo {
    # SCCM AdminService needs a server, a port and a credential. Consumed by
    # Get-ConnectionInfo when Connect-SCCM_ProjectAPI requests "SCCM".
    return @{
        Server = $true
        Port = $true
        Credential = $true
    }
}
