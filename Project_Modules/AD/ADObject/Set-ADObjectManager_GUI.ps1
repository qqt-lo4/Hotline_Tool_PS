function Set-ADObjectManager_GUI {
    Param(
        [Parameter(Mandatory, Position = 0)]
        [object]$ADObject
    )
    Begin {
        $sConfirmMessage = "You will change manager for $($ADObject.name). Do you confirm?"
        $sYesButtonText = "&Yes, change manager to %name%"
        $sNoButtonText = "&No, select another manager"
        $sCancelButtonText = "&Cancel, go back to previous menu without change"    
    }
    Process {
        $oSelectedManager = Find-ADObject -HeaderString "Please select a manager for $($ADObject.name)" -User `
                                          -Confirm -ConfirmMessage $sConfirmMessage `
                                          -YesButtonText $sYesButtonText `
                                          -NoButtonText $sNoButtonText `
                                          -CancelButtonText $sCancelButtonText
        if ($oSelectedManager.Type -eq "Action") {
            if ($oSelectedManager.Action -in @("Back", "Cancel")) {
                return New-DialogResultAction -Action "Back"
            } else {
                #$oSelectedManager.Action -eq "Exit"
                return $oSelectedManager
            }
        } else {
            $oConnectInfo = Get-ConnectionInfo -Name "ADRW" 
            try {
                $oCredential = New-Object System.Management.Automation.PSCredential($oConnectInfo.Username, $oConnectInfo.Password)
                Set-ADObjectManager -ADObject $ADObject -Manager $oSelectedManager.Value -Credential $oCredential | Out-Null           
                $sObjectType = (Get-Culture).TextInfo.ToTitleCase($ADObject.PSTypeNames[0].SubString(2).ToLower())             
                Show-ShortMessage -Message "$sObjectType manager changed succesfully" -MessageColor Green
            } catch {
                Show-ShortMessage -Message $_.Exception.InnerException.Message -MessageColor Red -SeparatorColor Red
            }
            return New-DialogResultAction -Action "Refresh"                                    
        }
    }
}
