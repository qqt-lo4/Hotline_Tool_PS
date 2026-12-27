function Get-ProjectModule {
    # Lists the modules of the Project_Modules folder that can be enabled or
    # disabled at runtime (every folder but Base). Loaded tells whether the
    # module is currently imported; Enabled is its state in $Global:Config.Modules;
    # Requires lists the project modules it depends on (Get-ProjectModuleRequirement).
    Param(
        [string]$Name
    )
    $sProjectModulesDir = Split-Path -Parent $MyInvocation.MyCommand.Module.ModuleBase
    $aDirs = Get-ChildItem -Path $sProjectModulesDir -Directory |
        Where-Object { $_.Name -ne 'Base' } |
        Where-Object { (-not $Name) -or ($_.Name -eq $Name) } |
        Sort-Object -Property Name
    foreach ($oDir in $aDirs) {
        $sPath = $oDir.FullName.TrimEnd('\')
        $oLoaded = Get-Module -Name $oDir.Name |
            Where-Object { $_.ModuleBase.TrimEnd('\') -eq $sPath } |
            Select-Object -First 1
        [pscustomobject]@{
            Name     = $oDir.Name
            Path     = $sPath
            Loaded   = [bool]$oLoaded
            Enabled  = Test-ScriptModuleEnabled -Name $oDir.Name
            Requires = @(Get-ProjectModuleRequirement -Path $sPath | Where-Object { $_ -ne 'Base' })
        }
    }
}
