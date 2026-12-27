function Invoke-ProjectModuleManager {
    # Advanced menu screen listing the Project_Modules modules: selecting one
    # enables or disables it right away (no restart needed).
    $iFocusedRow = 0
    while ($true) {
        $aModules = @(Get-ProjectModule)
        $aDialogRows = @(
            New-CLIDialogSeparator -Text "Manage modules" -AutoLength
        )
        for ($i = 0; $i -lt $aModules.Count; $i++) {
            $oModule = $aModules[$i]
            # Returns the module index (and nothing else) so the list keeps its focus.
            $sbToggle = [scriptblock]::Create("`$null = Switch-ProjectModule ""$($oModule.Name)""; $i")
            $hButton = if ($oModule.Loaded) {
                @{ Text = "[x] $($oModule.Name)"; ForegroundColor = [System.ConsoleColor]::Green }
            } else {
                # Say why a module cannot be loaded right now.
                $aMissing = @($oModule.Requires | Where-Object { -not (Get-Module -Name $_) })
                $sSuffix = if ($aMissing.Count -gt 0) { " (requires $($aMissing -join ', '))" } else { "" }
                @{ Text = "[ ] $($oModule.Name)$sSuffix"; ForegroundColor = [System.ConsoleColor]::DarkGray }
            }
            $aDialogRows += New-CLIDialogButton @hButton -Object $sbToggle -AddNewLine
        }
        $aDialogRows += New-CLIDialogSeparator -AutoLength
        $aDialogRows += Get-GoTo_ProjectMenu
        $oDialog = New-CLIDialog -Rows $aDialogRows -FocusedRow $iFocusedRow
        $oDialogResult = Invoke-CLIDialog -InputObject $oDialog -Execute
        if ($oDialogResult -is [int]) {
            # A module was toggled: redraw the list, focus kept on that module.
            $iFocusedRow = $oDialogResult
            continue
        }
        if ($oDialogResult) {
            switch -Wildcard ($oDialogResult.PSTypeNames[0]) {
                "DialogResult.Action.Exit" {
                    return $oDialogResult
                }
                "DialogResult.Action.Back" {
                    if ($oDialogResult.Depth -eq 0) {
                        $oDialogResult.Depth += 1
                        return $oDialogResult
                    }
                }
            }
        }
    }
}

function Switch-ProjectModule {
    # Enables a disabled module or disables an enabled one, and says which.
    Param(
        [Parameter(Mandatory, Position = 0)]
        [string]$Name
    )
    $oModule = Get-ProjectModule -Name $Name
    try {
        if ($oModule.Loaded) {
            $aAlong = @(Disable-ProjectModule -Name $Name)
            $sAlong = if ($aAlong.Count -gt 0) { " (also unloaded: $($aAlong -join ', '))" } else { "" }
            Write-Host "Module $Name disabled$sAlong" -ForegroundColor DarkYellow
        } else {
            $aAlong = @(Enable-ProjectModule -Name $Name)
            $sAlong = if ($aAlong.Count -gt 0) { " (also loaded: $($aAlong -join ', '))" } else { "" }
            Write-Host "Module $Name enabled$sAlong" -ForegroundColor Green
        }
    } catch {
        Write-Host "Module $Name : $($_.Exception.Message)" -ForegroundColor Red
    }
}
