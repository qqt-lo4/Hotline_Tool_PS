function Get-IMCAllDeviceLinks {
    <#
    .SYNOPSIS
        Gets all device links across all custom views in IMC

    .DESCRIPTION
        Iterates through all custom views in HPE IMC and collects all device
        links. Filters out links with no left device and returns a simplified
        view with device IDs and labels.

    .PARAMETER HPEIMCAPI
        The IMC API connection object. Defaults to $Global:HPEIMCAPI.

    .OUTPUTS
        [PSCustomObject[]]. Device links with id, leftDeviceId, leftDeviceLabel, rightDeviceId, rightDeviceLabel.

    .EXAMPLE
        $allLinks = Get-IMCAllDeviceLinks

    .NOTES
        Author  : Loïc Ade
        Version : 1.0.0
    #>

    Param(
        [object]$HPEIMCAPI
    )
    Begin {
        $oHPEIMCAPI = if ($HPEIMCAPI) { $HPEIMCAPI } else { $Global:HPEIMCAPI }
        $aViews = (Get-IMCCustomView -HPEIMCAPI $oHPEIMCAPI).customView
        $hViews = @{}
        $aAllViewLinks = @()
    }
    Process {
        foreach ($oView in $aViews) {
            $hViews.($oView.symbolId) = $oView
            $aViewLinks = Get-IMCDeviceLink -HPEIMCAPI $oHPEIMCAPI -topoId $oView.symbolId
            foreach ($oLink in $aViewLinks.deviceLink) {
                $aAllViewLinks += $oLink
            }
        }
    }
    End {
        return $aAllViewLinks | Where-Object { $_.leftDeviceId -ne 0 } | Select-Object -Property @(
            @{l = "id"; e = {$_.id}}
            @{l = "leftDeviceId" ; e = {$_.leftDeviceId}}
            @{l = "leftDeviceLabel" ; e = {$_.leftSymbolName}}
            @{l = "rightDeviceId" ; e = {$_.rightDeviceId}}
            @{l = "rightDeviceLabel" ; e = {$_.rightSymbolName}}
        )
    }
}