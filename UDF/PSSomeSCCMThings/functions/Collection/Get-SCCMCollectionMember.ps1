function Get-SCCMCollectionMember {
    <#
    .SYNOPSIS
        Retrieves SCCM collection membership rows.

    .DESCRIPTION
        Queries SMS_FullCollectionMembership in one of two
        directions:

            -CollectionID : every (User / Device) member of the
                            named collection.
            -ResourceID   : every collection that contains the
                            given user / device resource.

        Both modes return raw membership rows (ResourceID, Name,
        Domain, ResourceType where 4 = User and 5 = Device,
        CollectionID, SiteCode). Filtering / shaping is left to
        the caller.

    .PARAMETER SCCMAPI
        SCCM connection. Defaults to $Global:SCCMAPI.

    .PARAMETER CollectionID
        Exact SCCM CollectionID. Returns its members.

    .PARAMETER ResourceID
        One or more SCCM ResourceIDs (numeric, exact). Returns
        every collection-membership row matching any of the given
        resources. Use the array form for batched cross-collection
        containment queries.

    .PARAMETER BatchSize
        Maximum number of ResourceID values per OData request when
        the caller passes an array. Default: 50.

    .OUTPUTS
        [PSCustomObject[]] - SMS_FullCollectionMembership rows.

    .EXAMPLE
        Get-SCCMCollectionMember -CollectionID 'SMS00001'

    .EXAMPLE
        # Reverse lookup: every collection that contains the
        # device whose ResourceID is 16777220.
        Get-SCCMCollectionMember -ResourceID 16777220

    .EXAMPLE
        # Batched cross-collection containment for a perimeter.
        Get-SCCMCollectionMember -ResourceID @(16777220, 16777221, 16777222)

    .NOTES
        Author  : Loic Ade
        Version : 1.1.0

        1.1.0 (2026-06-05, Loic Ade) - Accept int[] for -ResourceID.
                             Multi-value calls fan out into OR'd
                             OData filters chunked at -BatchSize so
                             the CMMC export's cross-collection
                             containment phase resolves in a handful
                             of round-trips instead of one per
                             device.

        1.0.0 (2026-05-29, Loic Ade) - Initial version.
    #>
    [CmdletBinding()]
    Param(
        [AllowNull()]
        [object]$SCCMAPI,

        [Parameter(Mandatory, ParameterSetName = 'ByCollection')]
        [string]$CollectionID,

        [Parameter(Mandatory, ParameterSetName = 'ByResource')]
        [int[]]$ResourceID,

        [int]$BatchSize = 50
    )
    Process {
        if ($PSCmdlet.ParameterSetName -eq 'ByCollection') {
            $sFilter = ConvertTo-SCCMODataFilter -Property 'CollectionID' -Pattern $CollectionID
            return Invoke-SCCMRestMethod -SCCMAPI $SCCMAPI -Class 'SMS_FullCollectionMembership' -Filter $sFilter
        }
        # ByResource: chunk into OR'd batches.
        if ($ResourceID.Count -eq 0) { return @() }
        $aResult = @()
        for ($iOffset = 0; $iOffset -lt $ResourceID.Count; $iOffset += $BatchSize) {
            $iEnd = [Math]::Min($iOffset + $BatchSize - 1, $ResourceID.Count - 1)
            $aBatch = $ResourceID[$iOffset..$iEnd]
            $sFilter = "(" + (($aBatch | ForEach-Object { "ResourceID eq $_" }) -join " or ") + ")"
            $aResult += @(Invoke-SCCMRestMethod -SCCMAPI $SCCMAPI -Class 'SMS_FullCollectionMembership' -Filter $sFilter)
        }
        return $aResult
    }
}
