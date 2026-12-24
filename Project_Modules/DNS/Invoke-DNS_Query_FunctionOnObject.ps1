function Invoke-DNS_Query_FunctionOnObject {
    Param(
        [Parameter(Mandatory, Position = 0)]
        [object]$DNSRecord
    )
    $oDNSQueryResult = Get-DNSQueryObject -Query $DNSRecord.Value -Type $DNSRecord.Type
    Show-CLIDialogObject $oDNSQueryResult
}