function Show-PAExecProjectMenu {
    Param(
        [Parameter(Mandatory, Position = 0)]
        [string]$Computer
    )
    $hPrefixOptions = @{
        Prefix = "  "
        FocusedPrefix = "> "
    }
    $sUsername = if ($Global:LastPAExecCredential) {
        $Global:LastPAExecCredential.Username
    } else {
        ""
    }
    $sPassword = if ($Global:LastPAExecCredential) {
        [System.Runtime.InteropServices.Marshal]::PtrToStringAuto([System.Runtime.InteropServices.Marshal]::SecureStringToBSTR($Global:LastPAExecCredential.Password))
    } else {
        ""
    }
    $aRows = @(
        New-CLIDialogSeparator -AutoLength -Text "PAexec"
        New-CLIDialogTextBox -Header "Computer" -Text $Computer @hPrefixOptions -HeaderSeparator " :  " -Name "Computer"
        New-CLIDialogTextBox -Header "Username" -Text $sUsername @hPrefixOptions -HeaderSeparator " :  " -Name "Username"
        New-CLIDialogTextBox -Header "Password" -Text $sPassword @hPrefixOptions -HeaderSeparator " :  " -Name "Password" -PasswordChar "*"
        New-CLIDialogObjectsRow @hPrefixOptions -Header "Options" -Row @(
            New-CLIDialogCheckBox -Text "System account" -Underline 0 -Keyboard F -Name "System"
        )
        New-CLIDialogObjectsRow @hPrefixOptions -Row @(
            New-CLIDialogSpace -Length 11
            New-CLIDialogButton -Text "cmd" -Underline 0 -Validate -Keyboard m
            New-CLIDialogButton -Text "powershell" -Underline 0 -Keyboard P
            New-CLIDialogButton -Text "pwsh" -Underline 1 -Keyboard W
            New-CLIDialogButton -Text "Cancel" -Underline 0 -Cancel -Keyboard C
        )
    )
    $oDialog = New-CLIDialog -Rows $aRows
    $oDialogResult = Invoke-CLIDialog -InputObject $oDialog -Execute
    if ($oDialogResult.PSTypeNames[0] -in @("DialogResult.Action.Validate", "DialogResult.Value")) {
        $hRunPAExecArgs = $oDialogResult.DialogResult.Form.GetValue($true)
        if (($hRunPAExecArgs.Username -ne $null) -and ($hRunPAExecArgs.Username -ne $null) -and ($hRunPAExecArgs.Username -ne "")) {
            $sUsername = $hRunPAExecArgs.Username
            $ssPassword = $hRunPAExecArgs.Password
            $oCred = New-Object System.Management.Automation.PSCredential($sUsername, $ssPassword)
            $Global:LastPAExecCredential = $oCred
        }
        $sShell = $oDialogResult.DialogResult.Button.GetText()
        $hRunPAExecArgs.$sShell = $true
        Invoke-PAExecRemoteShell @hRunPAExecArgs | Out-Null
    }
}
