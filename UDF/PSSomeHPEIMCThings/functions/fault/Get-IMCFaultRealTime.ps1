function Get-IMCFaultRealTime {
    <#
    .SYNOPSIS
        Gets real-time fault data from IMC

    .DESCRIPTION
        Retrieves real-time fault and alarm information from HPE IMC
        for a given operator.

    .PARAMETER HPEIMCAPI
        The IMC API connection object. Defaults to $Global:HPEIMCAPI.

    .PARAMETER operatorName
        The operator name to query faults for. Defaults to the connected username.

    .OUTPUTS
        [Object]. Real-time fault data from IMC.

    .EXAMPLE
        $realTimeFaults = Get-IMCFaultRealTime

    .NOTES
        Author  : Loïc Ade
        Version : 1.0.0
    #>

    Param(
        [object]$HPEIMCAPI,
        [string]$operatorName
    )
    Begin {
        $oHPEIMCAPI = if ($HPEIMCAPI) { $HPEIMCAPI } else { $Global:HPEIMCAPI }
        $hParam = @{
            operatorName = if ($operatorName) { $operatorName } else { $oHPEIMCAPI.Username }
        }
    }
    Process {
        $oHPEIMCAPI.CallAPIGet("fault/faultRealTime", $hParam)
    }
}
