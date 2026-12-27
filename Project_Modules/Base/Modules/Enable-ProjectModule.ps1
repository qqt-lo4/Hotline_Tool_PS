function Enable-ProjectModule {
    # Imports a Project_Modules module at runtime: its _Menu.ps1 / _Properties.ps1
    # register its buttons and properties, shown on the next object display.
    # Refused while a module it requires is not loaded. Once it is loaded, the
    # modules that require it and are still enabled in the configuration are
    # loaded again too (they were unloaded along with it).
    # The state is saved in the Modules section of the domain config file.
    # Returns the names of the dependent modules loaded along with it.
    Param(
        [Parameter(Mandatory, Position = 0)]
        [string]$Name
    )
    $oModule = Get-ProjectModule -Name $Name
    if (-not $oModule) {
        throw [System.ArgumentException] "$Name is not a module of the Project_Modules folder"
    }
    $aMissing = @($oModule.Requires | Where-Object { -not (Get-Module -Name $_) })
    if ($aMissing.Count -gt 0) {
        throw "requires $($aMissing -join ', '): enable it first"
    }
    if (-not $oModule.Loaded) {
        # -Global: imported from a function, the module would otherwise only be
        # visible in this function's scope.
        Import-Module $oModule.Path -Global -Force -WarningAction SilentlyContinue -ErrorAction Stop
    }
    Set-ProjectModuleState -Name $Name -Enabled $true

    # Bring back the enabled dependents, level by level.
    $aLoadedAlong = @()
    do {
        $bProgress = $false
        foreach ($oCandidate in @(Get-ProjectModule | Where-Object { (-not $_.Loaded) -and $_.Enabled -and ($_.Requires.Count -gt 0) })) {
            $bReady = -not @($oCandidate.Requires | Where-Object { -not (Get-Module -Name $_) })
            if ($bReady) {
                Import-Module $oCandidate.Path -Global -Force -WarningAction SilentlyContinue -ErrorAction Stop
                $aLoadedAlong += $oCandidate.Name
                $bProgress = $true
            }
        }
    } while ($bProgress)
    return , $aLoadedAlong
}
