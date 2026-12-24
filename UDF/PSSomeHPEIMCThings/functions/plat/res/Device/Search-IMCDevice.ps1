function Search-IMCDevice {
    <#
    .SYNOPSIS
        Searches for a device in IMC by IP, MAC, ID, or label

    .DESCRIPTION
        Searches for a device in HPE IMC using automatic detection of the search
        type. Accepts an IP address, MAC address, numeric device ID, or device label
        and routes to the appropriate API query.

    .PARAMETER HPEIMCAPI
        The IMC API connection object. Defaults to $Global:HPEIMCAPI.

    .PARAMETER Device
        The search term: IP address, MAC address, device ID, or device label.

    .OUTPUTS
        [Object[]]. Array of matching devices, or $null if not found.

    .EXAMPLE
        $device = Search-IMCDevice "10.0.0.1"

    .EXAMPLE
        $device = Search-IMCDevice "AA:BB:CC:DD:EE:FF"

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
    }
    Process {
        $oResult = if ($Device -match (Get-IPRegex -FullLine)) {
            Get-IMCResourceDevice -HPEIMCAPI $oHPEIMCAPI -ip $Device
        } elseif ($Device -match (Get-MacAddressRegex -FullLine)) {
            $oSelectString = Select-String -InputObject $Device -Pattern "[a-fA-F0-9]" -AllMatches
            $aHexItems = (($oSelectString.Matches.Groups | Where-Object { $_.Success }).Value)
            $sMac = "" + $aHexItems[0] + $aHexItems[1] + ":" + $aHexItems[2] + $aHexItems[3] + ":" + $aHexItems[4] + $aHexItems[5] + ":" `
                       + $aHexItems[6] + $aHexItems[7] + ":" + $aHexItems[8] + $aHexItems[9] + ":" + $aHexItems[10] + $aHexItems[11]
            Get-IMCResourceDevice -HPEIMCAPI $oHPEIMCAPI -mac $sMac
        } elseif ($Device -match "^[0-9]+$") {
            Get-IMCResourceDevice -HPEIMCAPI $oHPEIMCAPI -id $Device
        } else {
            Get-IMCResourceDevice -HPEIMCAPI $oHPEIMCAPI -label $Device
        }
        if ($oResult.device) {
            $aResult = @()
            $aResult += $oResult.device
            return $aResult
        } else { 
            return $null
        }
    }
}