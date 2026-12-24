function Show-PuttyProjectMenu {
    Param(
        [Parameter(Mandatory, Position = 0)]
        [string]$Computer
    )
    $sUsername = if ($Global:LastPuttyCredential) {
        $Global:LastPuttyCredential.Username
    } else {
        ""
    }
    $sPassword = if ($Global:LastPuttyCredential) {
        [System.Runtime.InteropServices.Marshal]::PtrToStringAuto([System.Runtime.InteropServices.Marshal]::SecureStringToBSTR($Global:LastPuttyCredential.Password))
    } else {
        ""
    }
    $iFormIndex = if ($sUsername) {
        if ($sPassword) {
            3
        } else {
            2
        }
    } else {
        1
    }
    $aRows = @(
        New-CLIDialogSeparator -AutoLength -Text "putty"
        New-CLIDialogTextBox -Header "Computer" -Text $Computer -Prefix "  " -FocusedPrefix "> " -Name "Computer"
        New-CLIDialogTextBox -Header "Username" -Text $sUsername -Prefix "  " -FocusedPrefix "> " -Name "Username"
        New-CLIDialogTextBox -Header "Password" -Text $sPassword -Prefix "  " -FocusedPrefix "> " -Name "Password" -PasswordChar "*"
        New-CLIDialogObjectsRow -Prefix "  " -FocusedPrefix "> " -Row @(
            New-CLIDialogSpace -Length 10
            New-CLIDialogButton -Text "&SSH" -Validate
            New-CLIDialogButton -Text "SSH v&1" -Keyboard NumPad1
            New-CLIDialogButton -Text "&Telnet"
            New-CLIDialogButton -Text "&Cancel"
        )
    )
    $oDialog = New-CLIDialog -Rows $aRows -FocusedRow $iFormIndex
    $oDialogResult = Invoke-CLIDialog $oDialog -Execute
    if ($oDialogResult.PSTypeNames[0] -eq "DialogResult.Action.Validate") {
        $hRunPuttyArgs = $oDialogResult.DialogResult.Form.GetValue($true)
        if (($hRunPuttyArgs.Username -ne $null) -and ($hRunPuttyArgs.Username -ne $null) -and ($hRunPuttyArgs.Username -ne "")) {
            $sUsername = $hRunPuttyArgs.Username
            $ssPassword = $hRunPuttyArgs.Password
            $oCred = New-Object System.Management.Automation.PSCredential($sUsername, $ssPassword)
            $Global:LastPuttyCredential = $oCred
        }
        switch ($oDialogResult.DialogResult.Button.GetText()) {
            "Telnet" {
                $hRunPuttyArgs.Telnet = $true
            }
            "SSH v1" {
                $hRunPuttyArgs.SSHv1 = $true
            }
            "SSH" {
                $hRunPuttyArgs.SSHv2 = $true
            }
        }
        Invoke-Putty @hRunPuttyArgs
    }
}
