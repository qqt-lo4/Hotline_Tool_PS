function Get-IMCDeviceAdditionalInfo {
    <#
    .SYNOPSIS
        Gets additional info for a device in IMC

    .DESCRIPTION
        Retrieves the additional (appended) information fields for a specific
        device in HPE IMC. Returns appendId, appendInfoName, and value for each field.

    .PARAMETER HPEIMCAPI
        The IMC API connection object. Defaults to $Global:HPEIMCAPI.

    .PARAMETER id
        The device ID.

    .PARAMETER AsHashtable
        Return results as ordered hashtables instead of PSCustomObjects.

    .OUTPUTS
        [PSCustomObject[]] or [OrderedDictionary[]]. Additional info fields.

    .EXAMPLE
        $info = Get-IMCDeviceAdditionalInfo -id 42

    .NOTES
        Author  : Loïc Ade
        Version : 1.0.0
    #>

    [CmdletBinding(DefaultParameterSetName = "all")]
    Param(
        [object]$HPEIMCAPI,
        [Parameter(Mandatory, Position = 0)]
        [int]$id,
        [switch]$AsHashtable
    )
    Begin {
        $oHPEIMCAPI = if ($HPEIMCAPI) { $HPEIMCAPI } else { $Global:HPEIMCAPI }
    }
    Process {
        $oResult = $oHPEIMCAPI.CallAPIGet("plat/res/devAppend/getAppendByDid/$id")
        if ($oResult) {
            if ($AsHashtable) {
                return $oResult.devAppend | ForEach-Object { [ordered]@{
                    appendId = $_.appendId
                    appendInfoName = $_.appendInfoName
                    value = $_.value
                } }
            } else {
                return $oResult.devAppend | ForEach-Object { [pscustomobject]@{
                    appendId = $_.appendId
                    appendInfoName = $_.appendInfoName
                    value = $_.value
                } }
            }
        } else {
            return $null
        }
    }
}