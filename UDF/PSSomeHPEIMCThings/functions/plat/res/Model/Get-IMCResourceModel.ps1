function Get-IMCResourceModel {
    <#
    .SYNOPSIS
        Gets device model resources from IMC

    .DESCRIPTION
        Retrieves device model information from HPE IMC. Can return a single
        model by ID or a filtered list of models with pagination.

    .PARAMETER HPEIMCAPI
        The IMC API connection object. Defaults to $Global:HPEIMCAPI.

    .PARAMETER id
        Model ID to retrieve a single model.

    .PARAMETER name
        Filter by model name.

    .PARAMETER sysOid
        Filter by system OID.

    .PARAMETER vendor
        Filter by vendor ID.

    .PARAMETER series
        Filter by device series ID.

    .PARAMETER category
        Filter by device category ID.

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
        [Object]. Device model data from IMC.

    .EXAMPLE
        $models = Get-IMCResourceModel -vendor 25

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
        [string]$sysOid,
        [Parameter(ParameterSetName = "list")]
        [int]$vendor,
        [Parameter(ParameterSetName = "list")]
        [int]$series,
        [Parameter(ParameterSetName = "list")]
        [int]$category,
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
            $oHPEIMCAPI.CallAPIGet("plat/res/model/{id}", $hParam)
        } else {
            $oHPEIMCAPI.CallAPIGet("plat/res/model", $hParam)
        }
    }
}