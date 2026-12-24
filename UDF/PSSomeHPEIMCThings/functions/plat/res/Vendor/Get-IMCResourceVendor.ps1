function Get-IMCResourceVendor {
    <#
    .SYNOPSIS
        Gets vendor resources from IMC

    .DESCRIPTION
        Retrieves vendor information from HPE IMC. Can return a single vendor
        by ID or a filtered list with pagination.

    .PARAMETER HPEIMCAPI
        The IMC API connection object. Defaults to $Global:HPEIMCAPI.

    .PARAMETER id
        Vendor ID to retrieve a single vendor.

    .PARAMETER name
        Filter by vendor name.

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
        [Object]. Vendor data from IMC.

    .EXAMPLE
        $vendors = Get-IMCResourceVendor -name "HP"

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
        [bool]$total = $false
    )
    Begin {
        $oHPEIMCAPI = if ($HPEIMCAPI) { $HPEIMCAPI } else { $Global:HPEIMCAPI }
        $hParam = Get-FunctionParameters -RemoveParam "HPEIMCAPI"
    }
    Process {
        if ($PSCmdlet.ParameterSetName -eq "id") {
            $oHPEIMCAPI.CallAPIGet("plat/res/vendor/{id}", $hParam)
        } else {
            $oHPEIMCAPI.CallAPIGet("plat/res/vendor", $hParam)
        }
    }
}