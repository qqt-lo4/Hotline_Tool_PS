function Convert-DNS_QueryToAdvancedDNSQuery {
    Param(
        [Parameter(Position = 0)]
        [object]$InputObject
    )
    return Invoke-ResolveDNSGUI -InputObject $InputObject
}
