function Add-ADObjectMemberOf_GUI {
    Param(
        [Parameter(Mandatory, Position = 0)]
        [object]$ADObject
    )
    Begin {
        $sFindObjectHeaderMessage = "Please find groups to add ""$($ADObject.name)"""
        $sConfirmMessage = "You will add $($ADObject.name) to %count% groups. Are you sure?"
        $sYesTextButton = "&Yes, add $($ADObject.name) to %count% groups"
        $sNoTextButton = "&No, choose other groups"
        $sCancelTextButton = "&Cancel, go back to previous menu without modifications"
    }
    Process {
        $oObjects = Find-ADObject -HeaderString $sFindObjectHeaderMessage -MultiSelect -Group `
                                  -Confirm -ConfirmMessage $sConfirmMessage `
                                  -YesButtonText $sYesTextButton `
                                  -NoButtonText $sNoTextButton `
                                  -CancelButtonText $sCancelTextButton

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
                Add-ADObjectMemberOf -ADObject $ADObject -ADGroup $oObjects.Value -Credential $oCredential | Out-Null
                Show-ShortMessage -Message "Object added to the groups succesfully" -MessageColor Green
            } catch {
                Show-ShortMessage -Message $_.Exception.InnerException.Message -MessageColor Red -SeparatorColor Red
            }
            return New-DialogResultAction -Action "Refresh"
        }
    }
}
