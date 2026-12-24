function Invoke-ConnectionInfoManager {
    if ($Global:ConnectionInfo -and ($Global:ConnectionInfo.Keys.Count -gt 0)) {
        $aDialogRows = @(
            New-CLIDialogSeparator -Text "Manage Connection Info" -AutoLength
        )
        foreach ($app in $Global:ConnectionInfo.Keys) {
            $sb = [scriptblock]::Create("Edit-ConnectionInfo ""$app""")
            $aDialogRows += New-CLIDialogButton -Text $app -Object $sb -AddNewLine
        }
        $aDialogRows += New-CLIDialogSeparator -AutoLength
        $aDialogRows += Get-GoTo_ProjectMenu
        $oDialog = New-CLIDialog -Rows $aDialogRows
        while ($true) {
            $oDialogResult = Invoke-CLIDialog -InputObject $oDialog -Execute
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
        Write-Host "Not implemented yet" -ForegroundColor DarkYellow
    } else {
        Write-Host "No connection info stored in config yet" -ForegroundColor DarkYellow
        return New-DialogResultAction -Action Cancel
    }
}
