function Remove-ADGroupMember_GUI {
    Param(
        [Parameter(Mandatory, Position = 0)]
        [object]$ADGroup
    )
    Begin {
        if ($ADGroup.PSTypeNames[0] -ne "ADGroup") {
            throw [System.ArgumentOutOfRangeException] "`$ADGroup is not an ADGroup"
        }
        $aGroupMembers = Get-ADObjectListProperty -ADObject $ADGroup -Property "member" -ADObjectProperties @("name", "msds-principalname", "objectclass", "description", "useraccountcontrol", "distinguishedName") -UseGlobalCatalog
        $aSelectedProperties = @(
            @{l = "Name"        ; e = {$_.name}},
            @{l = "Domain"      ; e = {$_.'msds-principalname'.Split("\")[0]}},
            @{l = "Type"        ; e = {$_.objectclass}},
            @{
                l = "Description"
                e = {$_.description}
                AutoWidth = $true
            },
            @{l = "Enabled"     ; e = {
                try {
                    Test-ADObjectEnabled $_
                } catch {
                    ""
                }
            }}
        )
        $sHeaderMessage = "Please select objects to remove from ""$($ADGroup.name)"" group"
        $sConfirmMessage = "You will remove %count% objects from ""$($ADGroup.name)"" group. Do you confirm?"
        $sYesButtonText = "&Yes, remove %count% objects from group"
        $sNoButtonText = "&No, select other members to remove"
        $sCancelButtonText = "&Cancel, go back to previous menu without change"
    }
    Process {
        if ($aGroupMembers) {
            $aGroupMembers = $aGroupMembers | Sort-Object @("name")
            # was Select-CLIDialogObject
            $oObjects = Select-CLIDialogObjectInArray -Object $aGroupMembers -MultiSelect -SelectedObjectsUniqueProperty "adspath" `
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
                    foreach ($oObject in $oObjects.Value) {
                        Remove-ADGroupMember -ADGroup $ADGroup -Member $oObject -Credential $oCredential | Out-Null                        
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