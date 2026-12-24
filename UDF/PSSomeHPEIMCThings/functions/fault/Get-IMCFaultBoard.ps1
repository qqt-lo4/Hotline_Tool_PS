function Get-IMCFaultBoard {
    <#
    .SYNOPSIS
        Gets the IMC fault board summary

    .DESCRIPTION
        Retrieves the fault board from HPE IMC, which provides an overview
        of alarms and faults for a given operator.

    .PARAMETER HPEIMCAPI
        The IMC API connection object. Defaults to $Global:HPEIMCAPI.

    .PARAMETER operatorName
        The operator name to query faults for. Defaults to the connected username.

    .OUTPUTS
        [Object]. Fault board data from IMC.

    .EXAMPLE
        $faults = Get-IMCFaultBoard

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
        $oHPEIMCAPI.CallAPIGet("fault/faultBoard", $hParam)
    }
}
