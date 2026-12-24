function Update-ADUserManagedUsers_GUI {
    Param(
        [Parameter(Mandatory, Position = 0)]
        [object]$ADUser
    )
    Begin {
        if (-not ($ADUser.PSTypeNames[0] -eq "ADuser")) {
            throw "`$Manager is not an ADuser"
        }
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
            $sHeaderMessage = "Please select users that will have a new manager"
            $sConfirmMessage = "You will change manager for %count% users. Do you confirm?"
            $sYesButtonText = "&Yes, change manager for %count% users"
            $sNoButtonText = "&No, select other users that will have a new manager"
            $sCancelButtonText = "&Cancel, go back to previous menu without change"    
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
                $oNewManager = Find-ADObject -SelectHeaderMessage "Please select a new manager for $($oObjects.ValueCount()) users" -User
                if ($oNewManager.Type -eq "Action") {
                    return $oNewManager
                }              
                $oConnectInfo = Get-ConnectionInfo -Name "ADRW" 
                try {
                    $oCredential = New-Object System.Management.Automation.PSCredential($oConnectInfo.Username, $oConnectInfo.Password)
                    Update-ADUserManager -ADUsers $oObjects.Value -Manager $oNewManager.Value -Credential $oCredential | Out-Null
                    Show-ShortMessage -Message "Manager changed succesfully" -MessageColor Green
                } catch {
                    Show-ShortMessage -Message $_.Exception.InnerException.Message -MessageColor Red -SeparatorColor Red
                }
                return New-DialogResultAction -Action "Refresh"
            }
        }
    }
}
