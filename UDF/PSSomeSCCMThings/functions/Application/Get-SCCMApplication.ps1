function Get-SCCMApplication {
    <#
    .SYNOPSIS
        Retrieves SCCM Applications (latest revision by default).

    .DESCRIPTION
        Queries SMS_ApplicationLatest first - the AdminService view
        that exposes only the most recent revision of every
        application, which is what audit reports care about. When
        the requested CI_ID is not found in that view (older
        revision pinned by an assignment, application without a
        Latest projection), the function falls back to SMS_
        Application so the row still surfaces.

    .PARAMETER SCCMAPI
        SCCM connection. Defaults to $Global:SCCMAPI.

    .PARAMETER CIID
        One or more exact CI_IDs. Multi-value calls fan out into
        OR'd OData filters chunked at -BatchSize. Each batch is
        tried against SMS_ApplicationLatest first; any CI_ID not
        found in Latest is collected and re-batched against
        SMS_Application as a fallback so older revisions still
        surface.

    .PARAMETER Name
        Wildcard pattern matched against LocalizedDisplayName.

    .PARAMETER BatchSize
        Maximum number of CIID values per OData request when the
        caller passes an array. Default: 50.

    .OUTPUTS
        [PSCustomObject[]] - SMS_ApplicationLatest (or fallback
        SMS_Application) rows.

    .EXAMPLE
        Get-SCCMApplication -CIID 16842901

    .EXAMPLE
        Get-SCCMApplication -CIID @(16842901, 16842902, 16842903)

    .EXAMPLE
        Get-SCCMApplication -Name 'Acrobat*'

    .NOTES
        Author  : Loic Ade
        Version : 1.1.0

        1.1.0 (2026-06-05, Loic Ade) - Accept int[] for -CIID with
                             chunked OR'd OData filters via
                             -BatchSize. The fallback to
                             SMS_Application is now a SECOND
                             batched pass over the CIIDs not
                             surfaced by SMS_ApplicationLatest -
                             one combined round-trip group per
                             class instead of two per CI_ID.

        1.0.0 (2026-05-29, Loic Ade) - Initial version.
    #>
    [CmdletBinding(DefaultParameterSetName = 'All')]
    Param(
        [AllowNull()]
        [object]$SCCMAPI,

        [Parameter(Mandatory, ParameterSetName = 'ByCIID')]
        [int[]]$CIID,

        [Parameter(Mandatory, ParameterSetName = 'ByName')]
        [string]$Name,

        [int]$BatchSize = 50
    )
    Process {
        if ($PSCmdlet.ParameterSetName -eq 'ByName') {
            $sFilter = ConvertTo-SCCMODataFilter -Property 'LocalizedDisplayName' -Pattern $Name
            $aRows = Invoke-SCCMRestMethod -SCCMAPI $SCCMAPI -Class 'SMS_ApplicationLatest' -Filter $sFilter
            if ($aRows.Count -gt 0) { return $aRows }
            return Invoke-SCCMRestMethod -SCCMAPI $SCCMAPI -Class 'SMS_Application' -Filter $sFilter
        }
        if ($PSCmdlet.ParameterSetName -eq 'All') {
            return Invoke-SCCMRestMethod -SCCMAPI $SCCMAPI -Class 'SMS_ApplicationLatest'
        }
        # ByCIID: two-pass batched fetch.
        if ($CIID.Count -eq 0) { return @() }

        # Local helper: chunk a CIID list into OR'd batches against
        # the named class.
        $fnFetch = {
            Param([int[]]$Ids, [string]$Class)
            $aOut = @()
            for ($iOffset = 0; $iOffset -lt $Ids.Count; $iOffset += $BatchSize) {
                $iEnd    = [Math]::Min($iOffset + $BatchSize - 1, $Ids.Count - 1)
                $aBatch  = $Ids[$iOffset..$iEnd]
                $sFilter = "(" + (($aBatch | ForEach-Object { "CI_ID eq $_" }) -join " or ") + ")"
                $aOut += @(Invoke-SCCMRestMethod -SCCMAPI $SCCMAPI -Class $Class -Filter $sFilter)
            }
            return $aOut
        }

        # Pass 1: Latest projection.
        $aLatest = @(& $fnFetch $CIID 'SMS_ApplicationLatest')

        # Pass 2: fallback to SMS_Application for CIIDs not found
        # in Latest (rare - happens for older revisions pinned by
        # an assignment, or apps without a Latest projection).
        $hFound = @{}
        foreach ($oR in $aLatest) {
            if ($null -ne $oR.CI_ID) { $hFound[[int]$oR.CI_ID] = $true }
        }
        $aMissing = @($CIID | Where-Object { -not $hFound.ContainsKey([int]$_) })
        if ($aMissing.Count -eq 0) { return $aLatest }
        $aFallback = @(& $fnFetch $aMissing 'SMS_Application')
        return $aLatest + $aFallback
    }
}
