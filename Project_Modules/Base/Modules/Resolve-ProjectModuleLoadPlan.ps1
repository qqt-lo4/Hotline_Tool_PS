function Resolve-ProjectModuleLoadPlan {
    # Decides, for every module folder, whether it is loaded and in which order:
    # - a module is loaded when it is enabled in the configuration and every
    #   module it requires (Get-ProjectModuleRequirement) is loaded too;
    # - required modules come before the modules that need them.
    # Returns one object per folder: Name, Directory, Requires, Load, Reason.
    # Base is always loaded before the plan runs, so requiring it is satisfied.
    Param(
        [Parameter(Mandatory, Position = 0)]
        [AllowEmptyCollection()]
        [System.IO.DirectoryInfo[]]$ModuleDir
    )
    $hDirs = [ordered]@{}
    foreach ($oDir in $ModuleDir) {
        if (-not $hDirs.Contains($oDir.Name)) {
            $hDirs[$oDir.Name] = $oDir
        }
    }
    $hRequires = @{}
    foreach ($sName in $hDirs.Keys) {
        $hRequires[$sName] = @(Get-ProjectModuleRequirement -Path $hDirs[$sName].FullName | Where-Object { $_ -ne 'Base' })
    }

    $hLoad = @{}
    $hReason = @{}
    $hVisiting = @{}
    function Test-Loadable([string]$Name) {
        if ($hLoad.ContainsKey($Name)) { return $hLoad[$Name] }
        if ($hVisiting.ContainsKey($Name)) {
            $hReason[$Name] = "circular requirement"
            return $false
        }
        $hVisiting[$Name] = $true
        $bLoad = $true
        if (-not (Test-ScriptModuleEnabled -Name $Name)) {
            $bLoad = $false
            $hReason[$Name] = "disabled"
        } else {
            foreach ($sRequired in $hRequires[$Name]) {
                if (-not $hDirs.Contains($sRequired)) {
                    $bLoad = $false
                    $hReason[$Name] = "requires $sRequired (not found)"
                    break
                }
                if (-not (Test-Loadable $sRequired)) {
                    $bLoad = $false
                    # Keep "circular requirement" when the cycle came back here.
                    if ($hReason[$Name] -ne "circular requirement") {
                        $hReason[$Name] = "requires $sRequired"
                    }
                    break
                }
            }
        }
        $hVisiting.Remove($Name)
        $hLoad[$Name] = $bLoad
        return $bLoad
    }

    # Depth-first order: required modules first, folder order kept otherwise.
    $aOrder = New-Object System.Collections.ArrayList
    $hPlaced = @{}
    function Add-InOrder([string]$Name) {
        if ($hPlaced.ContainsKey($Name)) { return }
        $hPlaced[$Name] = $true
        foreach ($sRequired in $hRequires[$Name]) {
            if ($hDirs.Contains($sRequired)) { Add-InOrder $sRequired }
        }
        [void]$aOrder.Add($Name)
    }
    foreach ($sName in $hDirs.Keys) {
        [void](Test-Loadable $sName)
        Add-InOrder $sName
    }

    foreach ($sName in $aOrder) {
        [pscustomobject]@{
            Name      = $sName
            Directory = $hDirs[$sName]
            Requires  = $hRequires[$sName]
            Load      = $hLoad[$sName]
            Reason    = $hReason[$sName]
        }
    }
}
