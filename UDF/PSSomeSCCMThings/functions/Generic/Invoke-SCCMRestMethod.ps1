function Invoke-SCCMRestMethod {
    <#
    .SYNOPSIS
        Single entry point for querying the SCCM AdminService REST
        API.

    .DESCRIPTION
        Resolves the SCCM connection (parameter or $Global:SCCMAPI),
        builds the AdminService URL for the given WMI class with an
        optional OData filter or a direct key path, runs the HTTP GET,
        parses the JSON response, and returns the data.

        Every HTTP plumbing concern that historically lived in the
        $oSCCMAPI.CallAPI() ScriptMethod on the connection object is
        consolidated here. Connect-SCCMAPI builds a pure data
        carrier (Server, Port, BaseURL, Credential, IgnoreSSLError)
        and every Get-SCCM* helper goes through this wrapper. New
        cross-cutting concerns (retries, paging, alternate
        endpoints) land in one place.

        Two URL forms are supported:
          - Filter form (default): "<Class>?$filter=<Filter>". Returns
            a projection without lazy properties (the typical
            "give me all rows matching X" use case).
          - Key form (-Key <value>): "<Class>(<Key>)". Required to
            load AdminService lazy properties such as
            SMS_ConfigurationItem.SDMPackageXML. The $filter form
            silently returns null for these properties.

        Default return is the data array (the .value property of
        the AdminService envelope, or the response object itself
        wrapped in @() when AdminService returned a single instance
        unwrapped). Use -Raw to get the envelope { WebRequest, API }
        when the caller needs response metadata.

    .PARAMETER SCCMAPI
        The SCCM connection object built by Connect-SCCMAPI.
        Accepts $null - in that case Get-SCCMConnection falls back
        to $Global:SCCMAPI. Throws when neither is available.

    .PARAMETER Class
        WMI class name to query (e.g. "SMS_Collection",
        "SMS_FullCollectionMembership"). Required.

    .PARAMETER Filter
        Raw OData filter clause (e.g. "Name eq %27Foo%27"). Build
        it manually or via ConvertTo-SCCMODataFilter. Omitted ->
        the AdminService returns every row of the class. Mutually
        exclusive with -Key.

    .PARAMETER Key
        Primary-key value used to build the "<Class>(<Key>)" path
        form. Use when you need lazy properties loaded
        (SDMPackageXML, LocalizedInformation, LocalizedEulas ...).
        Mutually exclusive with -Filter.

    .PARAMETER Select
        OData $select column list. Restricts the AdminService
        response to the named columns - critical for high-cardinality
        classes (SMS_G_System_CI_ComplianceState rows carry 12+
        columns; consumers usually only need 3-4). Reduces both the
        network payload and the server-side serialisation cost.
        Only honoured on the filter route (-Key returns the full
        instance shape regardless of $select).

    .PARAMETER Raw
        Return the full envelope { WebRequest, API } instead of
        just the data array.

    .OUTPUTS
        [PSCustomObject[]] when called without -Raw (always wrapped
        in @() so single-row responses still iterate). The helper
        transparently follows @odata.nextLink pages so large
        responses come back as a single concatenated array.
        [PSCustomObject] with WebRequest + API properties when -Raw
        is set (Raw returns only the first page).

    .EXAMPLE
        Invoke-SCCMRestMethod -Class 'SMS_Collection'

    .EXAMPLE
        Invoke-SCCMRestMethod -Class 'SMS_Collection' `
            -Filter (ConvertTo-SCCMODataFilter -Property Name -Pattern 'PR-WKS-*')

    .EXAMPLE
        # Lazy property: SDMPackageXML is only loaded via the key form
        Invoke-SCCMRestMethod -Class 'SMS_ConfigurationItem' -Key 17067811

    .EXAMPLE
        $oRaw = Invoke-SCCMRestMethod -Class 'SMS_R_System' -Raw
        $oRaw.WebRequest.StatusCode

    .NOTES
        Author  : Loic Ade
        Version : 1.2.0

        1.2.0 (2026-06-05, Loic Ade) - Add -Select for OData column
                             projection (drops payload for
                             high-cardinality classes by 60-80%) and
                             follow @odata.nextLink so batched
                             filters that return more than the
                             AdminService default page size come
                             back complete.

        1.1.0 (2026-06-01, Loic Ade) - Add -Key parameter for the
                             "<Class>(<Key>)" path form. Robust
                             unwrap: AdminService returns either
                             { @odata.context, value: [...] } or a
                             direct instance object depending on the
                             class/route; handle both so single-row
                             key lookups don't silently return empty.

        1.0.0 (2026-05-29, Loic Ade) - Initial version. Absorbs every
                             line of the historical
                             $oSCCMAPI.CallAPI() ScriptMethod (URL
                             build, SSL handling, HTTP GET, JSON
                             parse) so the wrapper is the only place
                             that talks to the AdminService. Get-SCCM*
                             helpers all go through here.
    #>
    [CmdletBinding(DefaultParameterSetName = 'Filter')]
    Param(
        [AllowNull()]
        [object]$SCCMAPI,

        [Parameter(Mandatory, Position = 0)]
        [string]$Class,

        [Parameter(Position = 1, ParameterSetName = 'Filter')]
        [string]$Filter,

        [Parameter(Mandatory, ParameterSetName = 'Key')]
        [object]$Key,

        [Parameter(ParameterSetName = 'Filter')]
        [string[]]$Select,

        [switch]$Raw
    )

    Process {
        $oConnection = Get-SCCMConnection -SCCMAPI $SCCMAPI

        # Defensive: a session built by a non-canonical path might
        # lack the required fields. The minimum is BaseURL and a
        # Credential property.
        if (-not $oConnection.BaseURL -or -not $oConnection.Credential) {
            throw "Invoke-SCCMRestMethod : SCCM connection is missing BaseURL or Credential."
        }

        if ($oConnection.IgnoreSSLError) { Invoke-IgnoreSSL }

        $sUrl = if ($PSCmdlet.ParameterSetName -eq 'Key') {
            "$($oConnection.BaseURL)$Class($Key)"
        } else {
            # Build the filter route URL with any combination of
            # $filter / $select query string options.
            $aQs = @()
            if ($Filter)                { $aQs += "`$filter=$Filter" }
            if ($Select -and $Select.Count -gt 0) {
                $aQs += "`$select=" + (($Select | ForEach-Object { $_.Trim() } | Where-Object { $_ }) -join ',')
            }
            $sBase = "$($oConnection.BaseURL)$Class"
            if ($aQs.Count -gt 0) { "$sBase`?" + ($aQs -join '&') } else { $sBase }
        }

        Write-Verbose "SCCM API call: $sUrl"

        $oWebReq = Invoke-WebRequest -Uri $sUrl -Credential $oConnection.Credential -UseBasicParsing

        $oApi = if ($oWebReq.Content) {
            $oWebReq.Content | ConvertFrom-Json
        } else { $null }

        if ($Raw) {
            return [PSCustomObject]@{
                WebRequest = $oWebReq
                API        = $oApi
            }
        }

        # AdminService is inconsistent: the collection routes return
        # { @odata.context, value: [...] }, but the (key) path
        # sometimes returns the instance directly (especially for
        # CIs whose CI_ID is a primary key with no historical
        # duplicates) and sometimes still wraps it in a value
        # collection. Always probe for `value`; if absent, treat the
        # parsed object as the single row. Both shapes get returned
        # as an array so foreach loops downstream stay uniform.
        if ($null -eq $oApi) { return @() }
        if ($oApi.PSObject.Properties.Name -notcontains 'value') {
            # Single-instance key-path response. Pagination never
            # applies here.
            return @($oApi)
        }

        # Filter route: follow @odata.nextLink so a response larger
        # than the AdminService page size (default 1000) comes back
        # complete. Each follow-up GET is on the absolute nextLink
        # URL, no need to rebuild filter/select.
        $aAll = @($oApi.value)
        $sNext = $oApi.'@odata.nextLink'
        while ($sNext) {
            Write-Verbose "SCCM API call (next): $sNext"
            $oWebReqN = Invoke-WebRequest -Uri $sNext -Credential $oConnection.Credential -UseBasicParsing
            $oApiN = if ($oWebReqN.Content) { $oWebReqN.Content | ConvertFrom-Json } else { $null }
            if ($null -eq $oApiN) { break }
            if ($oApiN.PSObject.Properties.Name -contains 'value') { $aAll += @($oApiN.value) }
            $sNext = $oApiN.'@odata.nextLink'
        }
        return $aAll
    }
}
