function Show-PowershellProjectMenu {
    Param(
        [Parameter(Position = 0)]
        [string]$Computer
    )
    $sUsername = if ($Global:LastPowershellCredential) {
        $Global:LastPowershellCredential.Username
    } else {
        ""
    }
    $sPassword = if ($Global:LastPowershellCredential) {
        [System.Runtime.InteropServices.Marshal]::PtrToStringAuto([System.Runtime.InteropServices.Marshal]::SecureStringToBSTR($Global:LastPowershellCredential.Password))
    } else {
        ""
    }
    $aRows = @(
        New-CLIDialogSeparator -AutoLength -Text "Powershell"
        New-CLIDialogTextBox -Header "Computer" -Text $Computer -Prefix "  " -FocusedPrefix "> " -Name "ComputerName"
        New-CLIDialogTextBox -Header "Username" -Text $sUsername -Prefix "  " -FocusedPrefix "> " -Name "Username"
        New-CLIDialogTextBox -Header "Password" -Text $sPassword -Prefix "  " -FocusedPrefix "> " -Name "Password" -PasswordChar "*"
        New-CLIDialogTextBox -Header "Configuration name" -Prefix "  " -FocusedPrefix "> " -Name "ConfigurationName"
        New-CLIDialogObjectsRow -Prefix "  " -FocusedPrefix "> " -InvisibleHeader -Row @(
            New-CLIDialogButton -Text "Ok" -Underline 0 -Keyboard O -Validate
            New-CLIDialogButton -Text "Cancel" -Underline 0 -Cancel -Keyboard C
        )
    )
    $oDialog = New-CLIDialog -Rows $aRows
    $oDialogResult = Invoke-CLIDialog $oDialog -Execute
    if ($oDialogResult.PSTypeNames[0] -eq "DialogResult.Action.Validate") {
        $hRunPowershellArgs = $oDialogResult.DialogResult.Form.GetValue($true)
        $hEnterPSSessionArgs = @{
            ComputerName = $hRunPowershellArgs.ComputerName
        }
        if (($hRunPowershellArgs.Username -ne $null) -and ($hRunPowershellArgs.Username -ne $null) -and ($hRunPowershellArgs.Username -ne "")) {
            $sUsername = $hRunPowershellArgs.Username
            $ssPassword = $hRunPowershellArgs.Password
            $hEnterPSSessionArgs.Credential = New-Object System.Management.Automation.PSCredential($sUsername, $ssPassword)
            $Global:LastPowershellCredential = $hEnterPSSessionArgs.Credential
            $sPassword = [System.Runtime.InteropServices.Marshal]::PtrToStringAuto([System.Runtime.InteropServices.Marshal]::SecureStringToBSTR($ssPassword))
        }
        if ($hRunPowershellArgs.ConfigurationName -ne "") {
            $hEnterPSSessionArgs.ConfigurationName = $hRunPowershellArgs.ConfigurationName
        }
        Start-Process -FilePath "powershell" -ArgumentList "-NoExit -Command ""Enter-PSSession -ComputerName $($hRunPowershellArgs.ComputerName) -Credential (New-Object System.Management.Automation.PSCredential('$sUsername', ('$sPassword' | ConvertTo-SecureString -Force -AsPlainText)))"""
        Show-ShortMessage -Message "Running powershell remote to $($hRunPowershellArgs.ComputerName)"
    }
}
