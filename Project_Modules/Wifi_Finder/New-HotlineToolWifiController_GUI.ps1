function New-HotlineToolWifiController_GUI {
    Param()

    $aSupportedControllers = Get-Function "Get-*_WifiController_DefaultValues" | ForEach-Object -Begin { $aResult = @() } -Process { $aResult += . $_ } -End { $aResult }
    $hPrefixOptions = @{
        Prefix = "  "
        FocusedPrefix = "> "
    }
    $oDialogRows = @(
        New-CLIDialogSeparator -Text "New Wifi Controller" -AutoLength
        New-CLIDialogObjectsRow -MandatoryRadioButtonValue -Header "Type" @hPrefixOptions -Row @(
            $aSupportedControllers | ForEach-Object { New-CLIDialogRadioButton -Text $_.Name -Keyboard $_.Keyboard -Underline $_.Underline -Name $_.Name.Replace(" ", "") }
        )
        New-CLIDialogTextBox -Header "Username" -Name "Username" @hPrefixOptions -HeaderSeparator " :  "
        New-CLIDialogTextBox -Header "Password" -PasswordChar "*" -Name "Password" @hPrefixOptions -HeaderSeparator " :  "
        New-CLIDialogTextBox -Header "Location" -Name "Location" @hPrefixOptions -HeaderSeparator " :  "
        New-CLIDialogTextBox -Header "Address" -Name "Address" @hPrefixOptions -HeaderSeparator " :  "
        New-CLIDialogTextBox -Header "Port" -Name "Port" @hPrefixOptions -HeaderSeparator " :  " -Regex (Get-PortRegex)
        New-CLIDialogObjectsRow -InvisibleHeader @hPrefixOptions -Row @(
            New-CLIDialogButton -Text "Ok" -Keyboard O -Underline 0 -Validate
            New-CLIDialogButton -Text "Cancel" -Keyboard C -Underline 0 -Cancel
        )
    )

    $oDialogResult = Invoke-CLIDialog -InputObject (New-CLIDialog -Rows $oDialogRows) -Execute
    return $oDialogResult
}