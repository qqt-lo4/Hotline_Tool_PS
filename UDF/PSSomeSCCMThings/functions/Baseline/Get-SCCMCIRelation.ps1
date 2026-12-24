function Get-SCCMCIRelation {
    <#
    .SYNOPSIS
        Retrieves SCCM Configuration Item parent/child relations.

    .DESCRIPTION
        Queries SMS_CIRelation. Each row binds a FromCIID (typically
        a baseline) to a ToCIID (a contained CI) with a RelationType
        code (1 = direct reference, in practice).

        Walking from a baseline to its CIs is the typical use case:
        pass -FromCIID <baseline-CI_ID>, take the ToCIID values out
        of the result, then call Get-SCCMConfigurationItem on each.

    .PARAMETER SCCMAPI
        SCCM connection. Defaults to $Global:SCCMAPI.

    .PARAMETER FromCIID
        Exact parent CI_ID (e.g. a baseline's CI_ID).

    .PARAMETER ToCIID
        Exact child CI_ID.

    .OUTPUTS
        [PSCustomObject[]] - SMS_CIRelation rows.

    .EXAMPLE
        # CIs referenced by baseline CI_ID 16842764
        Get-SCCMCIRelation -FromCIID 16842764 |
            Select-Object -ExpandProperty ToCIID -Unique

    .NOTES
        Author  : Loic Ade
        Version : 1.0.1

        1.0.1 (2026-06-01, Loic Ade) - Use the correct
                             AdminService property names
                             FromCIID / ToCIID (no underscore).
                             The previous FromCI_ID / ToCI_ID
                             filter shape was rejected by the
                             AdminService with a 404 "no such
                             property" error.
        1.0.0 (2026-05-29, Loic Ade) - Initial version.
    #>
    [CmdletBinding(DefaultParameterSetName = 'All')]
    Param(
        [AllowNull()]
        [object]$SCCMAPI,

        [Parameter(Mandatory, ParameterSetName = 'FromCI')]
        [int]$FromCIID,

        [Parameter(Mandatory, ParameterSetName = 'ToCI')]
        [int]$ToCIID
    )
    Process {
        $sFilter = switch ($PSCmdlet.ParameterSetName) {
            'FromCI' { "FromCIID eq $FromCIID" }
            'ToCI'   { "ToCIID eq $ToCIID" }
            default  { $null }
        }
        return Invoke-SCCMRestMethod -SCCMAPI $SCCMAPI `
            -Class 'SMS_CIRelation' -Filter $sFilter
    }
}
