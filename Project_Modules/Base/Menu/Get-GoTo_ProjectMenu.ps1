function Get-GoTo_ProjectMenu {
    Param(
        [switch]$HideAdvanced,
        [switch]$HideSearch,
        [switch]$OnlyButtons
    )
    $aResultItems = @()
    $aResultItems += New-CLIDialogButton -Back -Text "Back" -Underline 0 -Keyboard B
    if (-not $HideSearch) {
        $aResultItems += New-CLIDialogButton -Text "Search for another object" -Underline 0 -Keyboard S -Object {
            $oSearch = Invoke-Search 
            return $oSearch
        }
    }
    if (-not $HideAdvanced) {
        $aResultItems += New-CLIDialogButton -Text "Advanced menu" -Underline 0 -Keyboard A -Object { Show-AdvancedMenu }
    }
    $aResultItems += New-CLIDialogButton -Text "Exit" -Underline 0 -Keyboard E -Exit
    if ($OnlyButtons) {
        return $aResultItems
    } else {
        return New-CLIDialogObjectsRow -Header "Go to" -Row $aResultItems
    }
}
