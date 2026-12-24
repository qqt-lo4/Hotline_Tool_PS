# ---------------------------------------------------------------------------
# Object-property registration for the Network module.
#   - IPAddress, IPRange, MACAddress, Network base properties.
#   - RDAPResponse properties (some shown conditionally via -Filter).
#   - NetworkMaskChanged had no active descriptors (legacy returned $null).
# RDAP helper functions used by the RDAPResponse expressions/filters live in
# PSSomeNetworkThings (functions\whois\Get-RDAPResponseProperty.ps1).
# ---------------------------------------------------------------------------

# --- IPAddress (Get-IPAddress_ObjectProperties) ---
Register-CLIObjectProperty -Type "IPAddress" -Function "" `
    -Name "IPAddress.IP" -Header "IP" `
    -Expression {$_.ToString()}

Register-CLIObjectProperty -Type "IPAddress" -Function "" `
    -Name "IPAddress.ReverseDNS" -Header "Reverse DNS" `
    -Expression {
            Write-Progress "Reverse DNS Query"
            (Resolve-DnsName $_.ToString() -Type "PTR" -ErrorAction SilentlyContinue).NameHost -join ", "
            Write-Progress "Reverse DNS Query" -Completed
        }

# --- IPRange (Get-IPRange_ObjectProperties) ---
Register-CLIObjectProperty -Type "IPRange" -Function "" `
    -Name "IPRange.First" -Header "First" `
    -Expression {$_.First}

Register-CLIObjectProperty -Type "IPRange" -Function "" `
    -Name "IPRange.Last" -Header "Last" `
    -Expression {$_.Last}

Register-CLIObjectProperty -Type "IPRange" -Function "" `
    -Name "IPRange.HostCount" -Header "Host Count" `
    -Expression {$_.Count}

# --- MACAddress (Get-MACAddress_ObjectProperties) ---
Register-CLIObjectProperty -Type "MACAddress" -Function "" `
    -Name "MACAddress.Value" -Header "Value" `
    -Expression {$_.OriginalValue}

Register-CLIObjectProperty -Type "MACAddress" -Function "" `
    -Name "MACAddress.Vendor" -Header "Vendor" `
    -Expression {
            $oui = if ($_.OUI) {
                $_.OUI
            } else {
                Get-MacOUI $_.ToString()
            }
            $oui.Vendor
        }

Register-CLIObjectProperty -Type "MACAddress" -Function "" `
    -Name "MACAddress.VendorAddress" -Header "Vendor Address" `
    -Expression {
            $oui = if ($_.OUI) {
                $_.OUI
            } else {
                Get-MacOUI $_.ToString()
            }
            $oui.VendorAddress
        }

# --- NetworkMaskChanged (Get-NetworkMaskChanged_ObjectProperties) ---
# Legacy function returned $null (all descriptors commented out); nothing to register.

# --- Network (Get-Network_ObjectProperties) ---
Register-CLIObjectProperty -Type "Network" -Function "" `
    -Name "Network.Network" -Header "Network" `
    -Expression {$_.Network}

Register-CLIObjectProperty -Type "Network" -Function "" `
    -Name "Network.Mask" -Header "Mask" `
    -Expression {$_.Mask.ToString() + " (/" + $_.Mask.GetMaskLength() + ")"}

Register-CLIObjectProperty -Type "Network" -Function "" `
    -Name "Network.UsableRange" -Header "Usable Range" `
    -Expression {$_.First.ToString() + "-" + $_.Last.ToString() + " (" + $_.UsableHosts + " hosts)"}

Register-CLIObjectProperty -Type "Network" -Function "" `
    -Name "Network.Broadcast" -Header "Broadcast" `
    -Expression {$_.Broadcast}

# --- RDAPResponse (Get-RDAPResponse_ObjectProperties) ---
# Descriptors that were appended conditionally in the legacy function are
# preserved here with an equivalent per-object -Filter.
Register-CLIObjectProperty -Type "RDAPResponse" -Function "" `
    -Name "RDAPResponse.Status" -Header "Status" `
    -Expression {$_.Status -join ", "}

Register-CLIObjectProperty -Type "RDAPResponse" -Function "" `
    -Name "RDAPResponse.Registration" -Header "Registration" `
    -Expression {Get-RDAPResponseEventDate $_ "registration"} `
    -Filter { Test-RDAPResponseEvent $args[0] "registration" }

Register-CLIObjectProperty -Type "RDAPResponse" -Function "" `
    -Name "RDAPResponse.Expiration" -Header "Expiration" `
    -Expression {($_.Events | Where-Object { $_.EventAction -eq "expiration" }).EventDate} `
    -Filter { $args[0].ObjectClassName -eq "domain" }

Register-CLIObjectProperty -Type "RDAPResponse" -Function "" `
    -Name "RDAPResponse.LastChanged" -Header "Last changed" `
    -Expression {($_.Events | Where-Object { $_.EventAction -eq "last changed" }).EventDate} `
    -Filter { Test-RDAPResponseEvent $args[0] "last changed" }

Register-CLIObjectProperty -Type "RDAPResponse" -Function "" `
    -Name "RDAPResponse.NameServers" -Header "Name servers" `
    -Expression {($_.Nameservers | Where-Object { $_.ObjectClassName -eq "nameserver"}).LdhName -join ", "} `
    -Filter { $args[0].ObjectClassName -eq "domain" }

Register-CLIObjectProperty -Type "RDAPResponse" -Function "" `
    -Name "RDAPResponse.Registrar" -Header "Registrar" `
    -Expression {Get-CleanRdapContact $_ "registrar"} `
    -Filter { Test-RdapContact $args[0] "registrar" }

Register-CLIObjectProperty -Type "RDAPResponse" -Function "" `
    -Name "RDAPResponse.Registrant" -Header "Registrant" `
    -Expression {Get-CleanRdapContact $_ "registrant"} `
    -Filter { Test-RdapContact $args[0] "registrant" }

Register-CLIObjectProperty -Type "RDAPResponse" -Function "" `
    -Name "RDAPResponse.Technical" -Header "Technical" `
    -Expression {Get-CleanRdapContact $_ "technical"} `
    -Filter { Test-RdapContact $args[0] "technical" }

Register-CLIObjectProperty -Type "RDAPResponse" -Function "" `
    -Name "RDAPResponse.Administrative" -Header "Administrative" `
    -Expression {Get-CleanRdapContact $_ "administrative"} `
    -Filter { Test-RdapContact $args[0] "administrative" }

Register-CLIObjectProperty -Type "RDAPResponse" -Function "" `
    -Name "RDAPResponse.Abuse" -Header "Abuse" `
    -Expression {Get-CleanRdapContact $_ "abuse"} `
    -Filter { Test-RdapContact $args[0] "abuse" }

Register-CLIObjectProperty -Type "RDAPResponse" -Function "" `
    -Name "RDAPResponse.Name" -Header "Name" `
    -Expression {$_.Name} `
    -Filter { [bool]$args[0].Name }

Register-CLIObjectProperty -Type "RDAPResponse" -Function "" `
    -Name "RDAPResponse.Type" -Header "Type" `
    -Expression {$_.Type} `
    -Filter { [bool]$args[0].Type }

Register-CLIObjectProperty -Type "RDAPResponse" -Function "" `
    -Name "RDAPResponse.Range" -Header "Range" `
    -Expression {
            $sPrefix = if ($_.IPVersion -eq "v4") {
                $_.CIDR.v4prefix
            } else {
                $_.CIDR.v6prefix
            }
            $sMaskLength = $_.CIDR[0]."length"
            $sPrefix + "/" + $sMaskLength + " " + $_.StartAddress + "-" + $_.EndAddress
        } `
    -Filter { $args[0].ObjectClassName -eq "ip network" }
