function Get-IMCResourceDeviceCategory {
    <#
    .SYNOPSIS
        Gets device categories from IMC

    .DESCRIPTION
        Retrieves device category information from HPE IMC. Can return a single
        category by ID or a filtered list with pagination.

    .PARAMETER HPEIMCAPI
        The IMC API connection object. Defaults to $Global:HPEIMCAPI.

    .PARAMETER id
        Category ID to retrieve a single category.

    .PARAMETER name
        Filter by category name.

    .PARAMETER start
        Pagination start index (default: 0).

    .PARAMETER size
        Pagination page size (default: 100).

    .PARAMETER orderBy
        Sort field (default: "id").

    .PARAMETER desc
        Sort descending.

    .PARAMETER total
        Return total count only.

    .OUTPUTS
        [Object]. Device category data from IMC.

    .EXAMPLE
        $categories = Get-IMCResourceDeviceCategory

    .NOTES
        Author  : Loïc Ade
        Version : 1.0.0
    #>

    Param(
        [object]$HPEIMCAPI,
        [Parameter(Mandatory, Position = 0, ParameterSetName = "id")]
        [int]$id,
        [Parameter(ParameterSetName = "list")]
        [string]$name,
        [Parameter(ParameterSetName = "list")]
        [int]$start = 0,
        [Parameter(ParameterSetName = "list")]
        [int]$size = 100,
        [Parameter(ParameterSetName = "list")]
        [string]$orderBy = "id",
        [Parameter(ParameterSetName = "list")]
        [bool]$desc = $false,
        [Parameter(ParameterSetName = "total")]
        [switch]$total = $false
    )
    Begin {
        $oHPEIMCAPI = if ($HPEIMCAPI) { $HPEIMCAPI } else { $Global:HPEIMCAPI }
        $hParam = Get-FunctionParameters -RemoveParam "HPEIMCAPI"
    }
    Process {
        if ($PSCmdlet.ParameterSetName -eq "id") {
            $oHPEIMCAPI.CallAPIGet("plat/res/category/{id}", $hParam)
        } else {
            $oHPEIMCAPI.CallAPIGet("plat/res/category", $hParam)
        }
    }
}