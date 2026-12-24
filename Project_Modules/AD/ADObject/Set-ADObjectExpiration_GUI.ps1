function Set-ADObjectExpiration_GUI {
    Param(
        [Parameter(Mandatory, Position = 0)]
        [object]$ADObject
    )

    Begin {
        function Get-ExpirationDialog {
            Param(
                [Parameter(Mandatory, Position = 0)]
                [object]$ADObject
            )
            if (-not (Test-ContainsArray $ADObject.PSObject.Properties.Name "accountexpires")) {
                Add-ADObjectProperties $ADObject "accountexpires" | Out-Null
            }
            $sDate = 
            $aDialogLines = @(
                New-CLIDialogSeparator -AutoLength -Text "Set Expiration Date for $($ADObject.name)"
                New-CLIDialogTextBox -Header "Date/Time" -Name "DateTime" -HeaderSeparator " :  " `
                                     -ValidationScript {
                                        Param(
                                            [Parameter(Mandatory, Position = 0)]
                                            [AllowEmptyString()]
                                            [string]$InputString
                                        )
                                        return ($InputString -eq "") -or (Test-StringIsDateTime $InputString)
                                     }`
                                     -ValueConvertFunction {
                                        Param(
                                            [Parameter(Mandatory, Position = 0)]
                                            [string]$InputString
                                        )
                                        if ($InputString -eq "") {
                                            return $InputString
                                        } else {
                                            return Test-StringIsDateTime $InputString
                                        }
                                     }`
                                     -Text $(if ($ADObject.accountexpires.IsNever()) { "" } else { $ADObject.accountexpires.GetDate().ToString() })
                New-CLIDialogObjectsRow -Header "Options" -Row @(
                    New-CLIDialogCheckBox -Text "&Never" -Name "Never" -Enabled $ADObject.accountexpires.IsNever()
                )
                New-CLIDialogSeparator -AutoLength
                New-CLIDialogObjectsRow -InvisibleHeader -Row @(
                    New-CLIDialogButton -Text "&Cancel" -Cancel -Keyboard C
                    New-CLIDialogButton -Text "&Exit" -Exit -Keyboard E
                )
            )
            return New-CLIDialog -Rows $aDialogLines -ValidateObject (New-CLIDialogButton -Validate -Text "Ok") 
        }

        function Get-ExpirationDialogResult {
            Param(
                [Parameter(Mandatory, Position = 0)]
                [object]$ADObject
            )
            $oDialog = Get-ExpirationDialog -ADObject $ADObject
            $oDialogResult = Invoke-CLIDialog -InputObject $oDialog -Execute -Validate
            switch ($oDialogResult.Action) {
                "Validate" {
                    return New-DialogResultValue -Value $oDialogResult.DialogResult.Form.GetValue($true)
                }
                default {
                    return $oDialogResult
                }
            }
        }
    }
    Process {
        $oConnectInfo = Get-ConnectionInfo -Name "ADRW" 

        try {
            $oDialogResult = Get-ExpirationDialogResult -ADObject $ADObject
            if ($oDialogResult.Type -eq "Value") {
                $oCredential = New-Object System.Management.Automation.PSCredential($oConnectInfo.Username, $oConnectInfo.Password)
                $dDate = $oDialogResult.Value.DateTime
                $bNever = $oDialogResult.Value.Never
                if ($bNever) {
                    Set-ADObjectExpiration -ADObject $ADObject -Never -Credential $oCredential
                    Show-ShortMessage -Message "$($ADObject.name) expiration set to never expire" -MessageColor DarkGreen
                    return New-DialogResultAction -Action "Refresh"
                } else {
                    if ($dDate) {
                        Set-ADObjectExpiration -ADObject $ADObject -Date $dDate -Credential $oCredential
                        Show-ShortMessage -Message "$($ADObject.name) expiration set to $dDate" -MessageColor DarkGreen
                        return New-DialogResultAction -Action "Refresh"
                    } else {
                        Show-ShortMessage -Message "No date set" -MessageColor Red -SeparatorColor White
                    }
                }
            } else {
                if ($oDialogResult.Type -eq "Action") {
                    if ($oDialogResult.Action -eq "Exit") {
                        return $oDialogResult
                    } else {
                        Show-ShortMessage -Message "Action canceled" -MessageColor DarkGreen
                    }
                } else {
                }
            }
        } catch {
            Show-ShortMessage -Message $_.Exception.InnerException.Message -MessageColor Red -SeparatorColor Red
        }    
    }
}
