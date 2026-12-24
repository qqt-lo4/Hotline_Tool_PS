function Get-IMCDeviceLink {
    <#
    .SYNOPSIS
        Gets device links for a topology in IMC

    .DESCRIPTION
        Retrieves the network links associated with a specific topology ID
        in HPE IMC.

    .PARAMETER HPEIMCAPI
        The IMC API connection object. Defaults to $Global:HPEIMCAPI.

    .PARAMETER topoId
        The topology ID to retrieve links for.

    .OUTPUTS
        [Object]. Device link data from IMC.

    .EXAMPLE
        $links = Get-IMCDeviceLink -topoId 1

    .NOTES
        Author  : Loïc Ade
        Version : 1.0.0
    #>

    Param(
        [object]$HPEIMCAPI,
        [Parameter(Mandatory, Position = 0)]
        [int]$topoId
    )
    Begin {
        $oHPEIMCAPI = if ($HPEIMCAPI) { $HPEIMCAPI } else { $Global:HPEIMCAPI }
    }
    Process {
        return $oHPEIMCAPI.CallAPIGet("plat/res/link", @{topoId = $topoId})
    }
}