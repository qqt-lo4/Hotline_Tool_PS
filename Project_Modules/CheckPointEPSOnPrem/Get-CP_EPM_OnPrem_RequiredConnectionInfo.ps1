function Get-CP_EPM_OnPrem_RequiredConnectionInfo {
    return @{
        Server = $true
        Port = $true
        Credential = $true
    }
}
