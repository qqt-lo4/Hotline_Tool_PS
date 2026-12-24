function Get-SCCMUser {
    <#
    .SYNOPSIS
        Retrieves a user resource from SCCM (SMS_R_User).

    .DESCRIPTION
        Queries the SCCM AdminService API for SMS_R_User rows.
        Use -ResourceID for an exact lookup (cheapest), -Name to
        wildcard-match against UserName / UniqueUserName, or
        -UserPrincipalName for a direct UPN match.

        Returned rows expose the discovery metadata the audit
        export uses to mark dormant or disabled accounts:
          UserAccountControl : AD bitfield. Bit 0x2 = account
                               disabled.
          Mail / MailUserName: primary email.
          FullUserName       : CN (display name).
          DistinguishedName  : AD location.

    .PARAMETER SCCMAPI
        The SCCM API connection object (from Connect-SCCMAPI).
        Defaults to $Global:SCCMAPI.

    .PARAMETER Name
        UserName pattern (wildcards via
        ConvertTo-SCCMODataFilter). Matched against
        SMS_R_User.UserName.

    .PARAMETER ResourceID
        Numeric ResourceID. Exact match.

    .PARAMETER UserPrincipalName
        UPN exact match (e.g. user@contoso.com).

    .OUTPUTS
        [PSCustomObject[]] - SMS_R_User rows.

    .EXAMPLE
        Get-SCCMUser -ResourceID 16793773

    .EXAMPLE
        Get-SCCMUser -Name 'jdoe'

    .PARAMETER BatchSize
        Maximum number of ResourceID values per OData request when
        the caller passes an array. Default: 50.

    .NOTES
        Author  : Loic Ade
        Version : 1.1.0

        1.1.0 (2026-06-05, Loic Ade) - Accept int[] for -ResourceID.
                             Multi-value calls fan out into OR'd
                             OData filters chunked at -BatchSize so
                             the CMMC export's per-user enrichment
                             phase resolves in a handful of round-
                             trips instead of one per user.

        1.0.0 (2026-06-02, Loic Ade) - Initial version. Built for
                             the CMMC export's user-collection
                             enrichment phase (display name +
                             email + disabled flag).
    #>
    [CmdletBinding(DefaultParameterSetName = 'ByName')]
    Param(
        [AllowNull()]
        [object]$SCCMAPI,

        [Parameter(Mandatory, ParameterSetName = 'ByName', Position = 0)]
        [string]$Name,

        [Parameter(Mandatory, ParameterSetName = 'ByResourceID')]
        [int[]]$ResourceID,

        [Parameter(Mandatory, ParameterSetName = 'ByUPN')]
        [string]$UserPrincipalName,

        [int]$BatchSize = 50
    )
    Process {
        if ($PSCmdlet.ParameterSetName -eq 'ByName') {
            $sFilter = ConvertTo-SCCMODataFilter -Property 'UserName' -Pattern $Name
            return Invoke-SCCMRestMethod -SCCMAPI $SCCMAPI -Class 'SMS_R_User' -Filter $sFilter
        }
        if ($PSCmdlet.ParameterSetName -eq 'ByUPN') {
            $sFilter = ConvertTo-SCCMODataFilter -Property 'UserPrincipalName' -Pattern $UserPrincipalName
            return Invoke-SCCMRestMethod -SCCMAPI $SCCMAPI -Class 'SMS_R_User' -Filter $sFilter
        }
        # ByResourceID: chunk into OR'd batches.
        if ($ResourceID.Count -eq 0) { return @() }
        $aResult = @()
        for ($iOffset = 0; $iOffset -lt $ResourceID.Count; $iOffset += $BatchSize) {
            $iEnd = [Math]::Min($iOffset + $BatchSize - 1, $ResourceID.Count - 1)
            $aBatch = $ResourceID[$iOffset..$iEnd]
            $sFilter = "(" + (($aBatch | ForEach-Object { "ResourceID eq $_" }) -join " or ") + ")"
            $aResult += @(Invoke-SCCMRestMethod -SCCMAPI $SCCMAPI -Class 'SMS_R_User' -Filter $sFilter)
        }
        return $aResult
    }
}
