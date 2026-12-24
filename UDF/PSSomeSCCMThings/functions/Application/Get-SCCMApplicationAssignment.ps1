function Get-SCCMApplicationAssignment {
    <#
    .SYNOPSIS
        Retrieves application deployments (assignments) from SCCM.

    .DESCRIPTION
        Queries SMS_ApplicationAssignment. Each row connects one or
        more AssignedCIs (application CI_IDs) to a
        TargetCollectionID, so the class is the join point between
        "what application" and "what scope".

        Filter by collection (the typical "what's deployed here?"
        question) or by assignment name. Without filter, returns
        every application assignment in the site.

    .PARAMETER SCCMAPI
        SCCM connection. Defaults to $Global:SCCMAPI.

    .PARAMETER CollectionID
        One or more target CollectionIDs (exact). Array form is
        fan-batched into OR'd OData filters.

    .PARAMETER AssignmentName
        Wildcard pattern matched against AssignmentName.

    .PARAMETER BatchSize
        Maximum number of CollectionID values per OData request
        when the caller passes an array. Default: 50.

    .OUTPUTS
        [PSCustomObject[]] - SMS_ApplicationAssignment rows.

    .EXAMPLE
        Get-SCCMApplicationAssignment -CollectionID 'SMS00001'

    .EXAMPLE
        Get-SCCMApplicationAssignment -CollectionID @('SMS00001','SMS00002','SMS00003')

    .NOTES
        Author  : Loic Ade
        Version : 1.1.0

        1.1.0 (2026-06-05, Loic Ade) - Accept string[] for
                             -CollectionID with chunked OR'd OData
                             filters via -BatchSize. Lets
                             Get-SCCMEffectiveApplication resolve a
                             wide containment set in a handful of
                             round-trips instead of one per
                             collection.

        1.0.0 (2026-05-29, Loic Ade) - Initial version.
    #>
    [CmdletBinding(DefaultParameterSetName = 'All')]
    Param(
        [AllowNull()]
        [object]$SCCMAPI,

        [Parameter(Mandatory, ParameterSetName = 'ByCollection')]
        [string[]]$CollectionID,

        [Parameter(Mandatory, ParameterSetName = 'ByName')]
        [string]$AssignmentName,

        [int]$BatchSize = 50
    )
    Process {
        if ($PSCmdlet.ParameterSetName -eq 'ByName') {
            $sFilter = ConvertTo-SCCMODataFilter -Property 'AssignmentName' -Pattern $AssignmentName
            return Invoke-SCCMRestMethod -SCCMAPI $SCCMAPI -Class 'SMS_ApplicationAssignment' -Filter $sFilter
        }
        if ($PSCmdlet.ParameterSetName -eq 'All') {
            return Invoke-SCCMRestMethod -SCCMAPI $SCCMAPI -Class 'SMS_ApplicationAssignment'
        }
        # ByCollection: chunk into OR'd batches with exact equality.
        if ($CollectionID.Count -eq 0) { return @() }
        $aResult = @()
        for ($iOffset = 0; $iOffset -lt $CollectionID.Count; $iOffset += $BatchSize) {
            $iEnd = [Math]::Min($iOffset + $BatchSize - 1, $CollectionID.Count - 1)
            $aBatch = $CollectionID[$iOffset..$iEnd]
            $sFilter = "(" + (($aBatch | ForEach-Object { "TargetCollectionID eq %27$_%27" }) -join " or ") + ")"
            $aResult += @(Invoke-SCCMRestMethod -SCCMAPI $SCCMAPI -Class 'SMS_ApplicationAssignment' -Filter $sFilter)
        }
        return $aResult
    }
}
