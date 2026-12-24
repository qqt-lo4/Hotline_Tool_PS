function Get-HPEIMC_RequiredConnectionInfo {
    <#
    .SYNOPSIS
        Returns the required connection fields for HPE IMC

    .DESCRIPTION
        Returns a hashtable describing which connection fields are required
        when connecting to HPE IMC (Server, Port, and Credential).

    .OUTPUTS
        [Hashtable]. Required connection fields with boolean values.

    .EXAMPLE
        $required = Get-HPEIMC_RequiredConnectionInfo

    .NOTES
        Author  : Loïc Ade
        Version : 1.0.0
    #>

    return @{
        Server = $true
        Port = $true
        Credential = $true
    }
}