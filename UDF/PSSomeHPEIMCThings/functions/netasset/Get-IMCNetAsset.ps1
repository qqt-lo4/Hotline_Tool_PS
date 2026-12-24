function Get-IMCNetAsset {
    <#
    .SYNOPSIS
        Gets network asset information from IMC

    .DESCRIPTION
        Retrieves network asset data from HPE IMC with optional filtering
        by name, description, serial number, physical class, and more.
        Supports pagination via start and size parameters.

    .PARAMETER HPEIMCAPI
        The IMC API connection object. Defaults to $Global:HPEIMCAPI.

    .PARAMETER assetName
        Filter by asset name.

    .PARAMETER assetDesc
        Filter by asset description.

    .PARAMETER assetPhyClass
        Filter by physical class identifier.

    .PARAMETER assetSerialNum
        Filter by serial number.

    .PARAMETER assetNum
        Filter by asset number.

    .PARAMETER assetIsFRU
        Filter by FRU (Field Replaceable Unit) flag.

    .PARAMETER assetPhysicalFlag
        Filter by physical flag.

    .PARAMETER assetVendorType
        Filter by vendor type.

    .PARAMETER assetDevice.name
        Filter by device name.

    .PARAMETER assetDevice.ip
        Filter by device IP address.

    .PARAMETER start
        Pagination start index (default: 0).

    .PARAMETER size
        Pagination page size (default: 1000).

    .PARAMETER total
        Return total count only.

    .OUTPUTS
        [Object]. Network asset data from IMC.

    .EXAMPLE
        $assets = Get-IMCNetAsset -assetSerialNum "ABC123"

    .NOTES
        Author  : Loïc Ade
        Version : 1.0.0
    #>

    Param(
        [object]$HPEIMCAPI,
        [string]$assetName,
        [string]$assetDesc,
        [int]$assetPhyClass,
        [string]$assetSerialNum,
        [string]$assetNum,
        [bigint]$assetIsFRU,
        [int]$assetPhysicalFlag,
        [string]$assetVendorType,
        [string]${assetDevice.name},
        [string]${assetDevice.ip},
        [int]$start = 0,
        [int]$size = 1000,
        [bool]$total = $false
    )
    Begin {
        $oHPEIMCAPI = if ($HPEIMCAPI) { $HPEIMCAPI } else { $Global:HPEIMCAPI }
        $hParam = Get-FunctionParameters -RemoveParam "HPEIMCAPI"
    }
    Process {
        $oHPEIMCAPI.CallAPIGet("netasset/asset", $hParam)
    }
}
