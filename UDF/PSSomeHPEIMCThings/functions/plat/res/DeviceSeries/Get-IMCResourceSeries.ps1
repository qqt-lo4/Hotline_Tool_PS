function Get-IMCResourceSeries {
    <#
    .SYNOPSIS
        Gets device series resources from IMC

    .DESCRIPTION
        Retrieves device series information from HPE IMC. Can return a single
        series by ID or a filtered list with pagination.

    .PARAMETER HPEIMCAPI
        The IMC API connection object. Defaults to $Global:HPEIMCAPI.

    .PARAMETER id
        Series ID to retrieve a single series.

    .PARAMETER seriesName
        Filter by series name.

    .PARAMETER vendorName
        Filter by vendor name.

    .PARAMETER managedOnly
        Return only managed series.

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
        [Object]. Device series data from IMC.

    .EXAMPLE
        $series = Get-IMCResourceSeries -vendorName "HP"

    .NOTES
        Author  : Loïc Ade
        Version : 1.0.0
    #>

    Param(
        [object]$HPEIMCAPI,
        [Parameter(Mandatory, Position = 0, ParameterSetName = "id")]
        [int]$id,
        [Parameter(ParameterSetName = "list")]
        [string]$seriesName,
        [Parameter(ParameterSetName = "list")]
        [string]$vendorName,
        [Parameter(ParameterSetName = "list")]
        [bool]$managedOnly = $false,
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
            $oHPEIMCAPI.CallAPIGet("plat/res/series/{id}", $hParam)
        } else {
            $oHPEIMCAPI.CallAPIGet("plat/res/series", $hParam)
        }
    }
}