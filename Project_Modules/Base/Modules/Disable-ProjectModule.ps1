function Disable-ProjectModule {
    # Unloads a Project_Modules module at runtime: removes its menu buttons,
    # properties and type aliases (restoring the entries it had replaced), then
    # removes the module and its functions from the session.
    # The loaded modules that require it are unloaded first, recursively; their
    # own state in the configuration is not changed, so they come back when the
    # module is enabled again.
    # The state is saved in the Modules section of the domain config file.
    # Connection info already entered ($Global:ConnectionInfo) is kept, so
    # enabling the module again does not ask for it again.
    # Returns the names of the dependent modules unloaded along with it.
    Param(
        [Parameter(Mandatory, Position = 0)]
        [string]$Name
    )
    $oModule = Get-ProjectModule -Name $Name
    if (-not $oModule) {
        throw [System.ArgumentException] "$Name is not a module of the Project_Modules folder"
    }
    $aAll = @(Get-ProjectModule)

    # Loaded dependents, deepest first.
    $aOrder = New-Object System.Collections.ArrayList
    function Add-Dependent([string]$Required) {
        foreach ($oDependent in @($aAll | Where-Object { $_.Loaded -and ($_.Requires -contains $Required) })) {
            if ($aOrder -notcontains $oDependent.Name) {
                Add-Dependent $oDependent.Name
                [void]$aOrder.Add($oDependent.Name)
            }
        }
    }
    Add-Dependent $Name

    foreach ($sToUnload in @($aOrder) + @($Name)) {
        $oToUnload = $aAll | Where-Object { $_.Name -eq $sToUnload } | Select-Object -First 1
        if ($oToUnload -and $oToUnload.Loaded) {
            Unregister-CLIModule -Name $sToUnload
            Get-Module -Name $sToUnload |
                Where-Object { $_.ModuleBase.TrimEnd('\') -eq $oToUnload.Path } |
                Remove-Module -Force
        }
    }
    Set-ProjectModuleState -Name $Name -Enabled $false
    return , @($aOrder)
}
