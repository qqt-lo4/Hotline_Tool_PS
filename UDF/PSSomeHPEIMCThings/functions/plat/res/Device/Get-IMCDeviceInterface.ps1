function Get-IMCDeviceInterface {
    <#
    .SYNOPSIS
        Gets device interfaces from IMC

    .DESCRIPTION
        Retrieves interfaces for a specific device in HPE IMC. Can return all
        interfaces with pagination or a single interface by ifIndex.

    .PARAMETER HPEIMCAPI
        The IMC API connection object. Defaults to $Global:HPEIMCAPI.

    .PARAMETER id
        The device ID.

    .PARAMETER ifIndex
        Specific interface index to retrieve.

    .PARAMETER start
        Pagination start index (default: 0).

    .PARAMETER size
        Pagination page size (default: 10).

    .OUTPUTS
        [Object]. Device interface data from IMC.

    .EXAMPLE
        $interfaces = Get-IMCDeviceInterface -id 42 -size 100

    .NOTES
        Author  : Loïc Ade
        Version : 1.0.0
    #>

    [CmdletBinding(DefaultParameterSetName = "all")]
    Param(
        [object]$HPEIMCAPI,
        [Parameter(Mandatory, Position = 0)]
        [int]$id,
        [Parameter(Mandatory, ParameterSetName = "index")]
        [int]$ifIndex,
        [Parameter(Position = 1, ParameterSetName = "all")]
        [int]$start = 0,
        [Parameter(Position = 2, ParameterSetName = "all")]
        [int]$size = 10
    )
    Begin {
        $oHPEIMCAPI = if ($HPEIMCAPI) { $HPEIMCAPI } else { $Global:HPEIMCAPI }
    }
    Process {
        if ($PSCmdlet.ParameterSetName -eq "all") {
            $hArgs = @{
                "start" = $start
                "size" = $size
            }
            $oHPEIMCAPI.CallAPIGet("plat/res/device/$id/interface", $hArgs)
        } else {
            $oHPEIMCAPI.CallAPIGet("plat/res/device/$id/interface/$ifIndex")
        }
    }
}