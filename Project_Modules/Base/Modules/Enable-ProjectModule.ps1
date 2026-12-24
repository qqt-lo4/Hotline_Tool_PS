function Enable-ProjectModule {
    # Imports a Project_Modules module at runtime: its _Menu.ps1 / _Properties.ps1
    # register its buttons and properties, shown on the next object display.
    # The state is saved in the Modules section of the domain config file.
    Param(
        [Parameter(Mandatory, Position = 0)]
        [string]$Name
    )
    $oModule = Get-ProjectModule -Name $Name
    if (-not $oModule) {
        throw [System.ArgumentException] "$Name is not a module of the Project_Modules folder"
    }
    if (-not $oModule.Loaded) {
        # -Global: imported from a function, the module would otherwise only be
        # visible in this function's scope.
        Import-Module $oModule.Path -Global -Force -WarningAction SilentlyContinue -ErrorAction Stop
    }
    Set-ProjectModuleState -Name $Name -Enabled $true
}
