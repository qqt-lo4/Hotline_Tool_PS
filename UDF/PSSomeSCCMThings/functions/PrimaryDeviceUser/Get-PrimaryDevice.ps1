function Get-PrimaryDevice {
    <#
    .SYNOPSIS
        Retrieves administrator-assigned primary device(s) for one
        or more SCCM users.

    .DESCRIPTION
        Queries SCCM user-machine relationships for the given domain
        user(s) and keeps only those marked as administrator-set
        (primary device affinity). Forwards array inputs to
        Get-UserMachineRelationship so a batch of users resolves in
        chunked OData calls instead of one-per-user round-trips.

    .PARAMETER SCCMAPI
        SCCM API connection. Defaults to $Global:SCCMAPI.

    .PARAMETER DomainUser
        One or more domain-qualified usernames (e.g. "CONTOSO\jdoe").

    .PARAMETER BatchSize
        Forwarded to Get-UserMachineRelationship. Default: 50.

    .OUTPUTS
        [PSCustomObject[]]. Primary device relationship objects with
        Machine, User, Active, Sources, and CreationTime.

    .EXAMPLE
        Get-PrimaryDevice -DomainUser "CONTOSO\jdoe"

    .EXAMPLE
        Get-PrimaryDevice -DomainUser @('CONTOSO\jdoe','CONTOSO\asmith')

    .NOTES
        Author  : Loïc Ade
        Version : 1.1.0

        1.1.0 (2026-06-05, Loïc Ade) - Accept string[] for DomainUser
                             and forward batching via -BatchSize.

        1.0.0 - Initial release.
    #>

    Param(
        [AllowNull()]
        [object]$SCCMAPI,
        [Parameter(Mandatory, Position = 0)]
        [ValidatePattern("^[a-zA-Z0-9_.-]+\\[a-zA-Z0-9_.-]+$")]
        [string[]]$DomainUser,
        [int]$BatchSize = 50
    )
    Process {
        $aUserMachineRelationship = Get-UserMachineRelationship -SCCMAPI $SCCMAPI -DomainUser $DomainUser -BatchSize $BatchSize
        return $aUserMachineRelationship | Where-Object { $_.Sources.Administrator }
    }
}
