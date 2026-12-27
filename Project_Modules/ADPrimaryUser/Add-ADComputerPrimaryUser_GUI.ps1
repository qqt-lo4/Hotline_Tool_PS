function Add-ADComputerPrimaryUser_GUI {
    # Makes users primary users of the computer: the computer is added to each
    # user's msDS-PrimaryComputer (ADRW account).
    Param(
        [Parameter(Mandatory, Position = 0)]
        [object]$Computer
    )
    $oSelected = Find-ADObject -HeaderString "Please select primary users for $($Computer.name)" `
                               -User -MultiSelect `
                               -Confirm -ConfirmMessage "You will add %count% primary users to $($Computer.name). Do you confirm?" `
                               -YesButtonText "&Yes, add %count% primary users" `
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
            Add-ADUserPrimaryComputer -ADUser $oUser -Computer $Computer -Credential $oCredential
        }
        Show-ShortMessage -Message "Primary users added successfully" -MessageColor Green
    } catch {
        $sError = if ($_.Exception.InnerException) { $_.Exception.InnerException.Message } else { $_.Exception.Message }
        Show-ShortMessage -Message $sError -MessageColor Red -SeparatorColor Red
    }
    return New-DialogResultAction -Action "Refresh"
}
