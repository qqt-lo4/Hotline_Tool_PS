function Get-PrimaryUser {
    <#
    .SYNOPSIS
        Retrieves administrator-assigned primary user(s) for one or
        more SCCM machines.

    .DESCRIPTION
        Queries SCCM user-machine relationships for the given
        machine(s) and keeps only those marked as administrator-set
        (primary user affinity). Forwards array inputs to
        Get-UserMachineRelationship so a batch of machines resolves
        in chunked OData calls instead of one-per-machine round-trips.

    .PARAMETER SCCMAPI
        SCCM API connection. Defaults to $Global:SCCMAPI.

    .PARAMETER Machine
        One or more computer names to look up.

    .PARAMETER BatchSize
        Forwarded to Get-UserMachineRelationship. Default: 50.

    .OUTPUTS
        [PSCustomObject[]]. Primary user relationship objects with
        Machine, User, Active, Sources, and CreationTime.

    .EXAMPLE
        Get-PrimaryUser -Machine "PC-001"

    .EXAMPLE
        Get-PrimaryUser -Machine @('PC-001','PC-002','PC-003')

    .NOTES
        Author  : Loïc Ade
        Version : 1.1.0

        1.1.0 (2026-06-05, Loïc Ade) - Accept string[] for Machine
                             and forward batching via -BatchSize.

        1.0.0 - Initial release.
    #>

    Param(
        [AllowNull()]
        [object]$SCCMAPI,
        [Parameter(Mandatory, Position = 0)]
        [string[]]$Machine,
        [int]$BatchSize = 50
    )
    Process {
        $aUserMachineRelationship = Get-UserMachineRelationship -SCCMAPI $SCCMAPI -Machine $Machine -BatchSize $BatchSize
        return $aUserMachineRelationship | Where-Object { $_.Sources.Administrator }
    }
}
