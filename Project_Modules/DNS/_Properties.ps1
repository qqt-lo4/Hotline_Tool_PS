# ---------------------------------------------------------------------------
# Property registrations for the DNS module's object views.
# Runs at module load (dot-sourced by the module), like _Menu.ps1.
# ---------------------------------------------------------------------------

# --- DNS_Query (base view; also the AdvancedDNSQuery view via the legacy alias) ---
Register-CLIObjectProperty -Type "DNS_Query" -Function "", "AdvancedDNSQuery" `
    -Name "DNS_Query.DNS" -Header "DNS" `
    -Expression { $_.DNS }
Register-CLIObjectProperty -Type "DNS_Query" -Function "", "AdvancedDNSQuery" `
    -Name "DNS_Query.Servers" -Header "Servers" `
    -Expression { $_.Servers -join ", " }
# Shown only when the object carries a QueryType (was a conditional append).
Register-CLIObjectProperty -Type "DNS_Query" -Function "", "AdvancedDNSQuery" `
    -Name "DNS_Query.QueryType" -Header "Query Type" `
    -Expression { $_.QueryType } `
    -Filter { [bool]$args[0].QueryType }
