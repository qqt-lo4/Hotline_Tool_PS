function Invoke-EPOSystemSearchResults_FunctionOnObject {
    Param(
        [Parameter(Mandatory, Position = 0)]
        [object]$EPOSystemSearchResult
    )
    if ($EPOSystemSearchResult.PSTypeNames[0] -eq "EPOSystem") {
        $oEPOSystem = Get-EPOSystemInfo $EPOSystemSearchResult."EPOComputerProperties.ParentID"
        return Show-CLIDialogObject $oEPOSystem "EPOSystem"
    } else {
        throw "Incompatible object, not an EPOSystem"
    }
}