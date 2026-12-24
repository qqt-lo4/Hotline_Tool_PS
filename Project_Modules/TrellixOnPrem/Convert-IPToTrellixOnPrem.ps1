function Convert-IPToTrellixOnPrem {
    Param(
        [Parameter(Mandatory, Position = 0)]
        [object]$Network
    ) 
    $hePOAPI = Get-ConnectionInfo -Name "McAfee"
    if ($hePOAPI) {
        Connect-ePOAPI @hePOAPI -GlobalVar -IgnoreSSLError
        $aFoundEPOSystems = Find-EPOSystemOnNetwork -ePOAPI $hePOAPI -Network $Network
        $hResult = @{
            Content = $aFoundEPOSystems
            Parameters = @{
                Properties = @(
                    @{N="System"; E={$_."EPOComputerProperties.ComputerName"}}
                    @{N="Domain"; E={$_."EPOComputerProperties.DomainName"}}
                    @{N="User"; E={$_."EPOComputerProperties.UserName"}}
                    @{N="IP"; E={$_."EPOComputerProperties.IPAddress"}}
                    @{N="Last Update"; E={([datetime]($_."EPOLeafNode.LastUpdate")).ToString("yyyy-MM-dd")}}
                    @{N="Tags"; E={$_."EPOLeafNode.Tags"}}
                )
            }
            Name = $Network.ToString()
            Category = "Trellix On-Prem Search Results"
        }
        $hResult.PSTypeNames.Insert(0, "EPOSystemSearchResults")
        return $hResult
    } else {
        Write-Host "Authentication canceled" -ForegroundColor Red
        return @{
            Type = "Action"
            Action = "Back"
        }
    }
    return $Network
}
Set-Alias "Convert-IPRangeToTrellixOnPrem" "Convert-IPToTrellixOnPrem"
Set-Alias "Convert-IPAddressToTrellixOnPrem" "Convert-IPToTrellixOnPrem"
Set-Alias "Convert-NetworkToTrellixOnPrem" "Convert-IPToTrellixOnPrem"
