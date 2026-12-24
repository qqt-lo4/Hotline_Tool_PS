function Get-SCCMCollection {
    <#
    .SYNOPSIS
        Retrieves SCCM collections by name pattern or CollectionID.

    .DESCRIPTION
        Queries SMS_Collection. -Name accepts a single-wildcard
        pattern (or exact value) translated by
        ConvertTo-SCCMODataFilter. Multi-wildcard patterns throw -
        the caller should pick one wildcard or query broader and
        filter client-side.

        Without -Name or -CollectionID the function returns every
        collection in the site.

    .PARAMETER SCCMAPI
        SCCM connection. Defaults to $Global:SCCMAPI.

    .PARAMETER Name
        Collection name pattern: "Foo", "Foo*", "*Foo" or "*Foo*".

    .PARAMETER CollectionID
        Exact SCCM CollectionID (e.g. "SMS00001", "STG00012").

    .OUTPUTS
        [PSCustomObject[]] - SMS_Collection rows.

    .EXAMPLE
        Get-SCCMCollection -Name 'PR-WKS-*'

    .EXAMPLE
        Get-SCCMCollection -CollectionID 'SMS00001'

    .NOTES
        Author  : Loic Ade
        Version : 1.0.0

        1.0.0 (2026-05-29, Loic Ade) - Initial version.
    #>
    [CmdletBinding(DefaultParameterSetName = 'All')]
    Param(
        [AllowNull()]
        [object]$SCCMAPI,

        [Parameter(Mandatory, ParameterSetName = 'Name', Position = 0)]
        [string]$Name,

        [Parameter(Mandatory, ParameterSetName = 'Id')]
        [string]$CollectionID
    )
    Process {
        $sFilter = switch ($PSCmdlet.ParameterSetName) {
            'Name' { ConvertTo-SCCMODataFilter -Property 'Name'         -Pattern $Name }
            'Id'   { ConvertTo-SCCMODataFilter -Property 'CollectionID' -Pattern $CollectionID }
            default { $null }
        }
        return Invoke-SCCMRestMethod -SCCMAPI $SCCMAPI -Class 'SMS_Collection' -Filter $sFilter
    }
}
