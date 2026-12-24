function Show-MSTSCProjectMenu {
    Param(
        [Parameter(Mandatory, Position = 0)]
        [string]$Computer
    )
    $hPrefixOptions = @{
        Prefix = "  "
        FocusedPrefix = "> "
    }
    $aRows = @(
        New-CLIDialogSeparator -AutoLength -Text "mstsc"
        New-CLIDialogTextBox -Header "Computer" -Text $Computer @hPrefixOptions -HeaderSeparator " :  " -Name "Computer"
        New-CLIDialogObjectsRow @hPrefixOptions -Header "Screen options" -Row @(
            New-CLIDialogCheckBox -Text "Full Screen" -Underline 0 -Keyboard F -Name "FullScreen"
            New-CLIDialogCheckBox -Text "All monitors" -Underline 4 -Keyboard M -Name "MultiMon"
        )
        New-CLIDialogObjectsRow @hPrefixOptions -Header "Other options" -Row @(
            New-CLIDialogCheckBox -Text "Admin session" -Underline 0 -Keyboard A -Name "Admin"
        )
        New-CLIDialogObjectsRow @hPrefixOptions -Row @(
            New-CLIDialogSpace -Length 17
            New-CLIDialogButton -Text "Ok" -Underline 0 -Validate -Keyboard O
            New-CLIDialogButton -Text "Cancel" -Underline 0 -Cancel -Keyboard C
        )
    )
    $oDialog = New-CLIDialog -Rows $aRows
    $oDialogResult = Invoke-CLIDialog -InputObject $oDialog -Execute
    switch ($oDialogResult.PSTypeNames[0]) {
        "DialogResult.Action.Validate" {
            $hRunMSTSCArgs = $oDialogResult.DialogResult.Form.GetValue($true)
            Invoke-MSTSC @hRunMSTSCArgs
        }
    }
}
