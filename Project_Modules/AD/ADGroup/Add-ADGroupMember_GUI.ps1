function Add-ADGroupMember_GUI {
    Param(
        [Parameter(Mandatory, Position = 0)]
        [object]$ADGroup
    )
    Begin {
        if ($ADGroup.PSTypeNames[0] -ne "ADGroup") {
            throw [System.ArgumentOutOfRangeException] "`$ADGroup is not an ADGroup"
        }
        $sFindObjectHeaderMessage = "Please find an object to add to group ""$($ADGroup.name)"""
        $sConfirmMessage = "You will add %count% members to group ""$($ADGroup.name)"". Are you sure?"
        $sYesTextButton = "&Yes, add these %count% members"
        $sNoTextButton = "&No, choose other new members"
        $sCancelTextButton = "&Cancel, go back to previous menu without modifications"
    }
    Process {
        $oObjects = Find-ADObject -HeaderString $sFindObjectHeaderMessage -MultiSelect -Computer -User -Group `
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
                Add-ADGroupMember -ADGroup $ADGroup -NewMember $oObjects.Value -Credential $oCredential | Out-Null
                Show-ShortMessage -Message "Members added succesfully" -MessageColor Green
            } catch {
                Show-ShortMessage -Message $_.Exception.InnerException.Message -MessageColor Red -SeparatorColor Red
            }
            return New-DialogResultAction -Action "Refresh"
        }
    }
}
