function Remove-ADUserPrimaryDevice_GUI {
    # Removes computers from the user's primary computers (ADRW account).
    Param(
        [Parameter(Mandatory, Position = 0)]
        [object]$ADUser
    )
    $aComputers = Get-ADPrimaryComputerLink -ADObject $ADUser `
                                        -AdditionalProperties @('operatingsystem', 'description')
    if ($aComputers.Count -eq 0) {
        Show-ShortMessage -Message "$($ADUser.name) has no primary computer in AD" -SeparatorColor White -MessageColor Yellow
        return New-DialogResultAction -Action "Back"
    }
    $oSelected = Select-CLIDialogObjectInArray -Object $aComputers -MultiSelect -SelectedObjectsUniqueProperty "adspath" `
                                               -SelectedColumns @(
                                                   @{ l = "Name"; e = { $_.name } }
                                                   @{ l = "Operating System"; e = { $_.operatingsystem } }
                                                   @{ l = "Description"; e = { $_.description }; AutoWidth = $true }
                                               ) `
                                               -SelectHeaderMessage "Select the primary computers to remove from $($ADUser.name)" `
                                               -Confirm -ConfirmMessage "You will remove %count% primary computers from $($ADUser.name). Do you confirm?" `
                                               -YesButtonText "&Yes, remove %count% primary computers" `
                                               -NoButtonText "&No, select other computers" `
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
        Remove-ADUserPrimaryComputer -ADUser $ADUser -Computer @($oSelected.Value) -Credential $oCredential
        Show-ShortMessage -Message "Primary computers removed successfully" -MessageColor Green
    } catch {
        $sError = if ($_.Exception.InnerException) { $_.Exception.InnerException.Message } else { $_.Exception.Message }
        Show-ShortMessage -Message $sError -MessageColor Red -SeparatorColor Red
    }
    return New-DialogResultAction -Action "Refresh"
}
