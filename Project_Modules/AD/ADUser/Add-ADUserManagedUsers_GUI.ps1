function Add-ADUserManagedUsers_GUI {
    Param(
        [Parameter(Mandatory, Position = 0)]
        [object]$ADUser
    )
    Begin {
        if ($ADUser.PSTypeNames[0] -ne "ADuser") {
            throw "`$ADuser is not a user"
        }
        $sConfirmMessage = "You will add $($ADUser.name) as manager for %count% users. Do you confirm?"
        $sYesButtonText = "&Yes, change manager to $($ADUser.name)"
        $sNoButtonText = "&No, select other users"
        $sCancelButtonText = "&Cancel, go back to previous menu without change"    
    }
    Process {
        $oSelectedUsers = Find-ADObject -HeaderString "Please select users to be managed by $($ADUser.name)" `
                                        -User -MultiSelect `
                                        -Confirm -ConfirmMessage $sConfirmMessage `
                                        -YesButtonText $sYesButtonText `
                                        -NoButtonText $sNoButtonText `
                                        -CancelButtonText $sCancelButtonText
        if ($oSelectedUsers.Type -eq "Action") {
            if ($oSelectedUsers.Action -in @("Back", "Cancel")) {
                return New-DialogResultAction -Action "Back"
            } else {
                #$oSelectedUsers.Action -eq "Exit"
                return $oSelectedUsers
            }
        } else {
            $oConnectInfo = Get-ConnectionInfo -Name "ADRW" 
            try {
                $oCredential = New-Object System.Management.Automation.PSCredential($oConnectInfo.Username, $oConnectInfo.Password)
                Add-ADUserManagedUsers -ADUser $ADUser -ManagedUsers $oSelectedUsers.Value -Credential $oCredential | Out-Null           
                Show-ShortMessage -Message "Manager changed succesfully" -MessageColor Green
            } catch {
                Show-ShortMessage -Message $_.Exception.InnerException.Message -MessageColor Red -SeparatorColor Red
            }
            return New-DialogResultAction -Action "Refresh"                                    
        }
    }
}