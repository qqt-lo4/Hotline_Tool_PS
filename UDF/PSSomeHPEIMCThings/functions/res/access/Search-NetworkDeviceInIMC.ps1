function Search-NetworkDeviceInIMC {
    <#
    .SYNOPSIS
        Searches for a network device in IMC using real-time locate

    .DESCRIPTION
        Locates a network device in HPE IMC using the real-time locate API.
        Accepts a MAC address, IP address, or DNS name and automatically detects
        the search type. DNS names are resolved to IP before searching.

    .PARAMETER HPEIMCAPI
        The IMC API connection object. Defaults to $Global:HPEIMCAPI.

    .PARAMETER Device
        The device identifier: MAC address, IP address, or DNS name.

    .OUTPUTS
        [Object]. Real-time locate result from IMC.

    .EXAMPLE
        $result = Search-NetworkDeviceInIMC "10.0.0.1"

    .EXAMPLE
        $result = Search-NetworkDeviceInIMC "switch01.domain.com"

    .NOTES
        Author  : Loïc Ade
        Version : 1.0.0
    #>

    Param(
        [object]$HPEIMCAPI,
        [Parameter(Mandatory, Position = 0)]
        [string]$Device
    )
    Begin {
        $oHPEIMCAPI = if ($HPEIMCAPI) { $HPEIMCAPI } else { $Global:HPEIMCAPI }
        $sRegex = "$(Get-MacAddressRegex -FullLine)|$(Get-IPRegex -FullLine)|$(Get-DNSRegex -FullLine)"
        $oSelectString = Select-String -InputObject $Device -Pattern $sRegex -AllMatches
        $hMatch = Convert-MatchInfoToHashtable -InputObject $oSelectString -ExcludeNumbers -ExcludeNull
        $iType, $sDevice = if ($hMatch.dns) {
            2, (Resolve-DnsName -Name $hMatch.dns).IP4Address
        } elseif ($hMatch.ipv4 -or $hMatch.ipv6) {
            2, $Device
        } elseif ($hMatch.mac) {
            1, $Device
        } else {
            throw "`$Device has an unknown format"
        }
        $hParam = @{
            type = $iType
            value = $sDevice
        }
    }
    Process {
        $oResult = $oHPEIMCAPI.CallAPIGet("res/access/realtimeLocate", $hParam)
        return $oResult
    }
}
