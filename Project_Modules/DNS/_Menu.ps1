# ---------------------------------------------------------------------------
# Menu registration for the DNS module.
# The DNS_Query object's own menu. The Refresh button is intentionally dropped:
# refresh is a form-level concern handled automatically by the object dialog
# (the DNS_Query object exposes a Refresh() method -> visible "Object" row + F5).
# ---------------------------------------------------------------------------

Register-CLIMenuButton -Type "DNS_Query" -Function "*" -MenuRow "DNS" `
    -Name "DNS_Query.DNS.RunAgain" -Text "Run again with options" `
    -Object { Show-CLIDialogObject $args[0] "Advanced DNS Query" }

Register-CLIMenuButton -Type "DNS_Query" -Function "*" -MenuRow "DNS" `
    -Name "DNS_Query.DNS.Whois" -Text "&Whois" `
    -Object {
        $sQueryType = $args[0].QueryType
        $sDNSQuery = $args[0].Query
        switch -Regex ($sQueryType) {
            { $_ -in "A", "AAAA", "A_AAAA", "CNAME" } { $sRDAPQuery = Get-DomainFromHostname $sDNSQuery }
            default { $sRDAPQuery = $sDNSQuery }
        }
        $oRDAPResponse = Invoke-RDAPQuery -Query $sRDAPQuery
        Show-CLIDialogObject $oRDAPResponse
    }

# "Go to IP" only for reverse (PTR) queries.
Register-CLIMenuButton -Type "DNS_Query" -Function "*" -MenuRow "DNS" `
    -Name "DNS_Query.DNS.GoToIP" -Text "Go to &IP" `
    -Filter { $args[0].QueryType -eq "PTR" } `
    -Object {
        $oIP = if ($args[0].Query -match (Get-IPRegex -FullLine -IPv4)) {
            New-IPv4Object -InputObject $args[0].Query
        } else {
            New-IPv6Object -InputObject $args[0].Query
        }
        Show-CLIDialogObject $oIP
    }
