function Set-ProjectModuleState {
    # Records whether a module is enabled, in memory ($Global:Config.Modules, read
    # by Test-ScriptModuleEnabled) and in the Modules section of the domain config
    # file (read at the next start).
    Param(
        [Parameter(Mandatory, Position = 0)]
        [string]$Name,
        [Parameter(Mandatory, Position = 1)]
        [bool]$Enabled
    )
    if ($null -eq $Global:Config) {
        $Global:Config = @{}
    }
    if ($Global:Config.Modules -isnot [System.Collections.IDictionary]) {
        $Global:Config.Modules = @{}
    }
    $Global:Config.Modules[$Name] = $Enabled
    Update-DomainConfigFile -Section Modules -Value @{ $Name = $Enabled } -Merge
}
