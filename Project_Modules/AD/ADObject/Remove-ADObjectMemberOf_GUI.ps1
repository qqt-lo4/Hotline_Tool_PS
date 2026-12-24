function Remove-ADObjectMemberOf_GUI {
    Param(
        [Parameter(Mandatory, Position = 0)]
        [object]$ADObject
    )
    Begin {
        $aObjectMemberOf = Get-ADObjectListProperty -ADObject $ADObject -Property "memberof" -ADObjectProperties @("name", "msds-principalname", "objectclass", "description", "distinguishedName") -UseGlobalCatalog
        $aSelectedProperties = @(
            @{l = "Name"        ; e = {$_.name}},
            @{l = "Domain"      ; e = {$_.'msds-principalname'.Split("\")[0]}},
            @{
                l = "Description"
                e = {$_.description}
                AutoWidth = $true
            }
        )
        $sHeaderMessage = "Please select groups to remove membership"
        $sConfirmMessage = "You will remove %count% group membership for ""$($ADObject.name)"". Do you confirm?"
        $sYesButtonText = "&Yes, remove %count% group membership"
        $sNoButtonText = "&No, select other groups to remove membership"
        $sCancelButtonText = "&Cancel, go back to previous menu without change"
    }
    Process {
        if ($aObjectMemberOf) {
            $aObjectMemberOf = $aObjectMemberOf | Sort-Object @("name")
            # was Select-CLIDialogObject
            $oObjects = Select-CLIDialogObjectInArray -Object $aObjectMemberOf -MultiSelect -SelectedObjectsUniqueProperty "adspath" `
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
                    foreach ($oADGroup in $oObjects.Value) {
                        Remove-ADGroupMember -ADGroup $oADGroup -Member $ADObject -Credential $oCredential | Out-Null                        
                    }
                    Show-ShortMessage -Message "Object removed from group succesfully" -MessageColor Green
                } catch {
                    Show-ShortMessage -Message $_.Exception.InnerException.Message -MessageColor Red -SeparatorColor Red
                }
                return New-DialogResultAction -Action "Refresh"
            }
        } else {
            Show-ShortMessage -Message """$($ADGroup.name)"" has no members" -MessageColor Yellow
        }
    }
}