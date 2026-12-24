function Disable-ProjectModule {
    # Unloads a Project_Modules module at runtime: removes its menu buttons,
    # properties and type aliases (restoring the entries it had replaced), then
    # removes the module and its functions from the session.
    # The state is saved in the Modules section of the domain config file.
    # Connection info already entered ($Global:ConnectionInfo) is kept, so
    # enabling the module again does not ask for it again.
    Param(
        [Parameter(Mandatory, Position = 0)]
        [string]$Name
    )
    $oModule = Get-ProjectModule -Name $Name
    if (-not $oModule) {
        throw [System.ArgumentException] "$Name is not a module of the Project_Modules folder"
    }
    if ($oModule.Loaded) {
        Unregister-CLIModule -Name $Name
        Get-Module -Name $Name |
            Where-Object { $_.ModuleBase.TrimEnd('\') -eq $oModule.Path } |
            Remove-Module -Force
    }
    Set-ProjectModuleState -Name $Name -Enabled $false
}
