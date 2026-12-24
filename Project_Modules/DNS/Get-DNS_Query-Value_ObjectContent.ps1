function Get-DNS_Query-Value_ObjectContent {
    Param(
        [Parameter(Mandatory, Position = 0)]
        [object]$DNSQuery
    )
    $aValue = $DNSQuery.Result
    $hResult = @{
        PropertyName = "Value"
        Properties = @(
            "Query"
            "Type"
            "TTL"
            "Value"
        )
        Value = $aValue
        EmptyMessage = "There is no result for this query"
        FriendlyPropertyName = "DNS Value"
    }
    return $hResult
}
Set-Alias -Name "Get-DNS_Query-AdvancedDNSQuery_ObjectContent" -Value "Get-DNS_Query-Value_ObjectContent"
