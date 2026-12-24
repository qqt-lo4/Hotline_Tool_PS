function Remove-ADUserManagedUsers_GUI {
    Param(
        [Parameter(Mandatory, Position = 0)]
        [object]$ADUser
    )
    Begin {
        if ($ADUser.PSTypeNames[0] -ne "ADuser") {
            throw "`$ADuser is not a user"
        }
        $sConfirmMessage = "You will remove $($ADUser.name) as manager for %count% users. Do you confirm?"
        $sYesButtonText = "&Yes, remove manager for %count% users"
        $sNoButtonText = "&No, select other users"
        $sCancelButtonText = "&Cancel, go back to previous menu without change"    
    }
    Process {
        if ($ADUser.directreports -eq $null) {
            Show-ShortMessage -Message "There is no user managed by $($ADUser.name)" -SeparatorColor White -MessageColor Yellow
        } else {
            $aDirectReports = Get-ADObjectListProperty -ADObject $ADUser -Property "directreports" -AdditionalProperties "msds-principalname"
            $aDirectReports = $aDirectReports | Sort-Object @("givenname", "sn")
            $aSelectedProperties = @(
                @{l = "First Name" ; e = {$_.givenname }}
                @{l = "Last Name" ; e = {$_.sn }}
                @{l = "Company" ; e = {$_.company }}
                @{l = "Enabled"; e = {Test-ADObjectEnabled $_}}
                @{l = "Description"; e = {$_.description}; AutoWidth = $true}
            )

            # was Select-CLIDialogObject
            $oObjects = Select-CLIDialogObjectInArray -Object $aDirectReports -MultiSelect -SelectedObjectsUniqueProperty "adspath" `
                                               -SelectedColumns $aSelectedProperties `
                                               -SelectHeaderMessage $sHeaderMessage `
                                               -Confirm -ConfirmMessage $sConfirmMessage `
                                               -YesButtonText $sYesButtonText `
                                               -NoButtonText $sNoButtonText `
                                               -CancelButtonText $sCancelButtonText
            if ($oObjects.Type -eq "Action") {
                if ($oObjects.Action -in @("Back", "Cancel")) {
                    return New-DialogResultAction -Action "Back"
                } else {
                    #$oObjects.Action -eq "Exit"
                    return $oObjects
                }
            } else {
                $oConnectInfo = Get-ConnectionInfo -Name "ADRW"
                try {
                    $oCredential = New-Object System.Management.Automation.PSCredential($oConnectInfo.Username, $oConnectInfo.Password)
                    foreach ($oUser in $oObjects.Value) {
                        Set-ADObjectManager -ADObject $oUser -Credential $oCredential | Out-Null           
                    }
                    Show-ShortMessage -Message "Manager removed succesfully" -MessageColor Green
                } catch {
                    Show-ShortMessage -Message $_.Exception.InnerException.Message -MessageColor Red -SeparatorColor Red
                }
                return New-DialogResultAction -Action "Refresh"                                    
            }

        }
   }
}