function Remove-ADComputerPrimaryUser_GUI {
    # Removes users from the computer's primary users: the computer is removed
    # from each selected user's msDS-PrimaryComputer (ADRW account).
    Param(
        [Parameter(Mandatory, Position = 0)]
        [object]$Computer
    )
    $aUsers = Get-ADPrimaryComputerLink -ADObject $Computer `
                                    -AdditionalProperties @('msds-principalname')
    if ($aUsers.Count -eq 0) {
        Show-ShortMessage -Message "$($Computer.name) has no primary user in AD" -SeparatorColor White -MessageColor Yellow
        return New-DialogResultAction -Action "Back"
    }
    $oSelected = Select-CLIDialogObjectInArray -Object $aUsers -MultiSelect -SelectedObjectsUniqueProperty "adspath" `
                                               -SelectedColumns @(
                                                   @{ l = "Principal Name"; e = { $_."msds-principalname" } }
                                                   @{ l = "First Name"; e = { $_.givenname } }
                                                   @{ l = "Last Name"; e = { $_.sn } }
                                               ) `
                                               -SelectHeaderMessage "Select the primary users to remove from $($Computer.name)" `
                                               -Confirm -ConfirmMessage "You will remove %count% primary users from $($Computer.name). Do you confirm?" `
                                               -YesButtonText "&Yes, remove %count% primary users" `
                                               -NoButtonText "&No, select other users" `
                                               -CancelButtonText "&Cancel, go back to previous menu without change"
    if ($oSelected.Type -eq "Action") {
        if ($oSelected.Action -in @("Back", "Cancel")) {
            return New-DialogResultAction -Action "Back"
        }
        return $oSelected
    }
    $oConnectInfo = Get-ConnectionInfo -Name "ADRW"
    if (-not $oConnectInfo) {
        return New-DialogResultAction -Action "Back"
    }
    try {
        $oCredential = New-Object System.Management.Automation.PSCredential($oConnectInfo.Username, $oConnectInfo.Password)
        foreach ($oUser in @($oSelected.Value)) {
            Remove-ADUserPrimaryComputer -ADUser $oUser -Computer $Computer -Credential $oCredential
        }
        Show-ShortMessage -Message "Primary users removed successfully" -MessageColor Green
    } catch {
        $sError = if ($_.Exception.InnerException) { $_.Exception.InnerException.Message } else { $_.Exception.Message }
        Show-ShortMessage -Message $sError -MessageColor Red -SeparatorColor Red
    }
    return New-DialogResultAction -Action "Refresh"
}
