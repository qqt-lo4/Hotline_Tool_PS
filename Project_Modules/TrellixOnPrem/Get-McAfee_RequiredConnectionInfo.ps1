function Get-TrellixOnPrem_RequiredConnectionInfo {
    return @{
        Server = $true
        Port = $true
        Credential = $true
    }
}
Set-Alias "Get-McAfee_RequiredConnectionInfo" "Get-TrellixOnPrem_RequiredConnectionInfo"
