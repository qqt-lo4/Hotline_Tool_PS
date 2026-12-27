function Add-ADUserPrimaryDevice_GUI {
    # Adds computers to the user's primary computers (ADRW account).
    Param(
        [Parameter(Mandatory, Position = 0)]
        [object]$ADUser
    )
    $oSelected = Find-ADObject -HeaderString "Please select primary computers for $($ADUser.name)" `
                               -Computer -MultiSelect `
                               -Confirm -ConfirmMessage "You will add %count% primary computers to $($ADUser.name). Do you confirm?" `
                               -YesButtonText "&Yes, add %count% primary computers" `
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
        Add-ADUserPrimaryComputer -ADUser $ADUser -Computer @($oSelected.Value) -Credential $oCredential
        Show-ShortMessage -Message "Primary computers added successfully" -MessageColor Green
    } catch {
        $sError = if ($_.Exception.InnerException) { $_.Exception.InnerException.Message } else { $_.Exception.Message }
        Show-ShortMessage -Message $sError -MessageColor Red -SeparatorColor Red
    }
    return New-DialogResultAction -Action "Refresh"
}
