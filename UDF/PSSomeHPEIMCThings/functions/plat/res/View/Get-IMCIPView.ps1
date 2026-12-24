function Get-IMCIPView {
    <#
    .SYNOPSIS
        Gets IP views from IMC

    .DESCRIPTION
        Retrieves IP view (subnet) information from HPE IMC. Can return a single
        IP view by ID or a filtered list with pagination.

    .PARAMETER HPEIMCAPI
        The IMC API connection object. Defaults to $Global:HPEIMCAPI.

    .PARAMETER id
        IP view ID to retrieve a single view.

    .PARAMETER resPrivilegeFilter
        Apply resource privilege filtering.

    .PARAMETER start
        Pagination start index (default: 0).

    .PARAMETER size
        Pagination page size (default: 100).

    .PARAMETER desc
        Sort descending.

    .PARAMETER total
        Return total count only.

    .PARAMETER status
        Filter by status.

    .PARAMETER showVergeNet
        Include verge networks.

    .PARAMETER showNullNet
        Include null networks.

    .OUTPUTS
        [Object]. IP view data from IMC.

    .EXAMPLE
        $ipViews = Get-IMCIPView -size 500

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
        [int]$start = 0,
        [Parameter(ParameterSetName = "list")]
        [int]$size = 100,
        [Parameter(ParameterSetName = "list")]
        [bool]$desc = $false,
        [Parameter(ParameterSetName = "total")]
        [bool]$total = $false,
        [Parameter(ParameterSetName = "list")]
        [int]$status,
        [Parameter(ParameterSetName = "list")]
        [bool]$showVergeNet = $false,
        [Parameter(ParameterSetName = "list")]
        [bool]$showNullNet = $false
    )
    Begin {
        $oHPEIMCAPI = if ($HPEIMCAPI) { $HPEIMCAPI } else { $Global:HPEIMCAPI }
        $hParam = Get-FunctionParameters -RemoveParam "HPEIMCAPI"
    }
    Process {
        if ($PSCmdlet.ParameterSetName -eq "id") {
            $oHPEIMCAPI.CallAPIGet("plat/res/view/ip/{id}", $hParam)
        } else {
            $oHPEIMCAPI.CallAPIGet("plat/res/view/ip", $hParam)
        }
    }
}