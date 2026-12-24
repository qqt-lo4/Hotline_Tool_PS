function Get-IMCTopoNodeAndLink {
    <#
    .SYNOPSIS
        Gets topology nodes and links from IMC

    .DESCRIPTION
        Retrieves the nodes and links for a specific topology in HPE IMC.

    .PARAMETER HPEIMCAPI
        The IMC API connection object. Defaults to $Global:HPEIMCAPI.

    .PARAMETER topoId
        The topology ID to retrieve nodes and links for.

    .OUTPUTS
        [Object]. Topology node and link data from IMC.

    .EXAMPLE
        $topo = Get-IMCTopoNodeAndLink -topoId 1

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
        return $oHPEIMCAPI.CallAPIGet("plat/res/topo/topoNodeAndLink/{topoId}", @{topoId = $topoId})
    }
}