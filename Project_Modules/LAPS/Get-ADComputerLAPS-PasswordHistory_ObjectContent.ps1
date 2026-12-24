function Get-ADComputerLAPS-PasswordHistory_ObjectContent {
    <#
    .SYNOPSIS
        Object content (paginated table) for the LAPS password history view.

    .DESCRIPTION
        Feeds the "Password History" view of an ADComputerLAPS object: the decrypted
        history entries already attached by Get-ADComputerLAPS ($Object."Password
        History") are rendered as a table (newest first).

    .PARAMETER ADComputerLAPS
        The ADComputerLAPS object (as returned by Get-ADComputerLAPS).

    .NOTES
        Author  : Loïc Ade
        Version : 1.0.0

        CHANGELOG:

        Version 1.0.0 - 2026-06-15 - Loïc Ade
            - Initial release.
    #>
    Param(
        [Parameter(Mandatory, Position = 0)]
        [object]$ADComputerLAPS
    )
    $hResult = @{
        PropertyName         = "Password History"
        FriendlyPropertyName = "LAPS password history"
        Properties           = @(
            @{ l = "Account"; e = { $_.Account } }
            @{ l = "Password"; e = { $_.Password } }
            @{ l = "Password Set Time"; e = { $_."Password Set Time" } }
            @{ l = "Authorized Decryptor"; e = { $_."Authorized Decryptor" } }
        )
        Sort                 = @(@{ Expression = "Password Set Time"; Descending = $true })
        Value                = $ADComputerLAPS."Password History"
        EmptyMessage         = "No password history available"
    }
    return $hResult
}
