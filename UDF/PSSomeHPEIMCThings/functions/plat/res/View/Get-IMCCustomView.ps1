function Get-IMCCustomView {
    <#
    .SYNOPSIS
        Gets custom views from IMC

    .DESCRIPTION
        Retrieves custom view information from HPE IMC. Can return a single
        custom view by ID or a filtered list.

    .PARAMETER HPEIMCAPI
        The IMC API connection object. Defaults to $Global:HPEIMCAPI.

    .PARAMETER id
        Custom view ID to retrieve a single view.

    .PARAMETER resPrivilegeFilter
        Apply resource privilege filtering.

    .PARAMETER name
        Filter by view name.

    .PARAMETER desc
        Sort descending.

    .PARAMETER total
        Return total count only.

    .OUTPUTS
        [Object]. Custom view data from IMC.

    .EXAMPLE
        $views = Get-IMCCustomView -name "My View"

    .NOTES
        Author  : Loïc Ade
        Version : 1.0.0
    #>

    [CmdletBinding(DefaultParameterSetName = "list")]
    Param(
        [object]$HPEIMCAPI,
        [Parameter(Mandatory, Position = 0, ParameterSetName = "id")]
        [int]$id,
        [Parameter(ParameterSetName = "list")]
        [bool]$resPrivilegeFilter = $false,
        [Parameter(ParameterSetName = "list")]
        [string]$name,
        [Parameter(ParameterSetName = "list")]
        [bool]$desc = $false,
        [Parameter(ParameterSetName = "total")]
        [switch]$total
    )
    Begin {
        $oHPEIMCAPI = if ($HPEIMCAPI) { $HPEIMCAPI } else { $Global:HPEIMCAPI }
        $hParam = Get-FunctionParameters -RemoveParam "HPEIMCAPI"
    }
    Process {
        if ($PSCmdlet.ParameterSetName -eq "id") {
            $oHPEIMCAPI.CallAPIGet("plat/res/view/custom/{id}", $hParam)
        } else {
            $oHPEIMCAPI.CallAPIGet("plat/res/view/custom", $hParam)
        }
    }
}