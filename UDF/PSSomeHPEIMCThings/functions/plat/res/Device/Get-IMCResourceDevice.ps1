function Get-IMCResourceDevice {
    <#
    .SYNOPSIS
        Gets device resources from IMC

    .DESCRIPTION
        Retrieves device information from HPE IMC. Can return a single device by ID
        or a filtered list of devices. Supports expanding related properties (vendor,
        model, asset, interface, additional info) with caching for performance.

    .PARAMETER HPEIMCAPI
        The IMC API connection object. Defaults to $Global:HPEIMCAPI.

    .PARAMETER id
        Device ID to retrieve a single device.

    .PARAMETER resPrivilegeFilter
        Apply resource privilege filtering.

    .PARAMETER operator
        Filter by operator name.

    .PARAMETER category
        Filter by device category ID.

    .PARAMETER label
        Filter by device label.

    .PARAMETER ip
        Filter by IP address.

    .PARAMETER mac
        Filter by MAC address.

    .PARAMETER status
        Filter by device status.

    .PARAMETER series
        Filter by device series ID.

    .PARAMETER contact
        Filter by contact information.

    .PARAMETER location
        Filter by location.

    .PARAMETER start
        Pagination start index (default: 0).

    .PARAMETER size
        Pagination page size (default: 10).

    .PARAMETER orderBy
        Sort field (default: "id").

    .PARAMETER desc
        Sort descending.

    .PARAMETER total
        Return total count only.

    .PARAMETER exact
        Use exact matching for filters.

    .PARAMETER ExpandProperty
        Expand related properties: vendor, model, asset, interface, append.

    .OUTPUTS
        [Object]. Device resource data from IMC.

    .EXAMPLE
        $devices = Get-IMCResourceDevice -ip "10.0.0.1"

    .EXAMPLE
        $device = Get-IMCResourceDevice -id 42 -ExpandProperty "vendor", "model"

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
        [string]$operator,
        [Parameter(ParameterSetName = "list")]
        [int]$category,
        [Parameter(ParameterSetName = "list")]
        [string]$label,
        [Parameter(ParameterSetName = "list")]
        [string]$ip,
        [Parameter(ParameterSetName = "list")]
        [string]$mac,
        [Parameter(ParameterSetName = "list")]
        [int]$status,
        [Parameter(ParameterSetName = "list")]
        [int]$series,
        [Parameter(ParameterSetName = "list")]
        [string]$contact,
        [Parameter(ParameterSetName = "list")]
        [string]$location,
        [Parameter(ParameterSetName = "list")]
        [int]$start = 0,
        [Parameter(ParameterSetName = "list")]
        [int]$size = 10,
        [Parameter(ParameterSetName = "list")]
        [string]$orderBy = "id",
        [Parameter(ParameterSetName = "list")]
        [bool]$desc = $false,
        [Parameter(ParameterSetName = "total")]
        [bool]$total = $false,
        [Parameter(ParameterSetName = "list")]
        [bool]$exact = $false,
        [string[]]$ExpandProperty
    )
    Begin {
        $oHPEIMCAPI = if ($HPEIMCAPI) { $HPEIMCAPI } else { $Global:HPEIMCAPI }
        $hParam = Get-FunctionParameters -RemoveParam "HPEIMCAPI", "ExpandProperty"
    }
    Process {
        $oResult = if ($PSCmdlet.ParameterSetName -eq "id") {
            $oHPEIMCAPI.CallAPIGet("plat/res/device/{id}", $hParam)
        } else {
            $oHPEIMCAPI.CallAPIGet("plat/res/device", $hParam)
        }
        if ($ExpandProperty) {
            $aResult = if ($PSCmdlet.ParameterSetName -eq "id") {
                $oResult
            } else {
                $oResult.device | Sort-Object symbolName
            }
            $hCache = @{}
            $aAssets = $null
            $hAssets = @{}
            $aExtendedDevices = @()
            for ($i = 0; $i -lt $aResult.Count; $i++) {
                $oItem = $aResult[$i]
                Write-Progress -Activity "Getting extended properties of IMC Devices" -PercentComplete (($i / $aResult.Count) * 100) -Status $oItem.label
                $oDevice = Get-IMCResourceDevice -id $oItem.Id -HPEIMCAPI $oHPEIMCAPI
                foreach ($sProperty in $ExpandProperty) {
                    if (($sProperty -in $oDevice.Keys) -and ($oDevice.$sProperty -match (Get-URIRegex))) {
                        $sURL = $oDevice.$sProperty
                        if ($hCache.ContainsKey($sURL)) {
                            $oValue = $hCache.$sURL
                        } else {
                            $oValue = $oHPEIMCAPI.CallAPIGet($oDevice.$sProperty)
                            $hCache.$sURL = $oValue
                        }
                        $oDevice.$sProperty = $oValue    
                    }
                }
                if (("vendor" -in $ExpandProperty) -and ("model" -in $ExpandProperty) -and ($oDevice.model.vendor -match (Get-URIRegex))) {
                    $sVendorURL = $oDevice.model.vendor
                    if ($hCache.ContainsKey($sVendorURL)) {
                        $oDevice.model.vendor = $hCache.$sVendorURL
                    } else {
                        $oVendor = $oHPEIMCAPI.CallAPIGet($sVendorURL)
                        $hCache.$sVendorURL = $oVendor
                        $oDevice.model.vendor = $oVendor
                    }
                }
                if ("asset" -in $ExpandProperty) {
                    if ($aAssets -eq $null) {
                        Write-Progress "Getting all assets"
                        $aAssets = Get-IMCNetAsset -assetPhyClass -1 -HPEIMCAPI $oHPEIMCAPI
                        foreach ($oAsset in $aAssets.netAsset) {
                            $hAssets.($oAsset.devId) = $oAsset
                        }
                        Write-Progress "Getting all assets" -Completed
                    }
                    if ($aAssets -ne $null) {
                        $oDevice.asset = $hAssets.($oDevice.id)
                    }
                }
                if ("interface" -in $ExpandProperty) {
                    $oDevice.interfaces = Get-IMCDeviceInterface -id $oDevice.id -size 10000 -HPEIMCAPI $oHPEIMCAPI
                }
                if ("append" -in $ExpandProperty) {
                    $oDevice.append = Get-IMCDeviceAdditionalInfo -id $oDevice.id -HPEIMCAPI $oHPEIMCAPI
                }
                $aExtendedDevices += $oDevice
            }
            Write-Progress -Activity "Getting extended properties of IMC Devices" -Completed
            if ($PSCmdlet.ParameterSetName -eq "id") {
                return $aExtendedDevices           
            } else {
                $oResult.device = $aExtendedDevices
                return $oResult
            }
        } else {
            return $oResult
        }
    }
}