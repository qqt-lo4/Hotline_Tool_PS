function Logoff-LockedOutUser_GUI {
    Param(
        [Parameter(Mandatory)]
        [object]$InputObject
    )
    switch ($InputObject.PSTypeNames[0]) {
        "AD User Locked Out Event" {
            $oPSCredDialogResult = Read-CLIDialogConnectionInfo -Credential -ConnectionInfo $Global:PSCred -AskInForm -HeaderAppName $InputObject.CallerComputerName -AddCancel
            if ($oPSCredDialogResult.PSTypeNames[0] -eq "DialogResult.Action.Cancel") {
                Write-host "Authentication canceled"
                return New-DialogResultAction "Cancel"
            }
            $oCred = $oPSCredDialogResult.Value.GetCredential()
            $sPrincipalName = $InputObject.User."msds-principalname"
            $aSessions = Get-RDSSession -ComputerName $InputObject.CallerComputerName -Credential $oCred -UserName $sPrincipalName
            if ($aSessions) {
                foreach ($oSession in $aSessions) {
                    try {
                        Stop-RDSSession -ComputerName $InputObject.CallerComputerName -Credential $oCred -SessionID $oSession.SessionId
                        Show-ShortMessage -Message "Log off session $($oSession.SessionId) on $($InputObject.CallerComputerName) successfully" -MessageColor Green
                    } catch {
                        Show-ShortMessage -Message "Log off session $($oSession.SessionId) on $($InputObject.CallerComputerName) failed" -MessageColor Red -SeparatorColor White
                    }
                }    
            } else {
                Show-ShortMessage -Message "No opened sessions for $sPrincipalName on $($InputObject.CallerComputerName)"
            }    
        }
        "AD User Locked Out Events" {
            $aLockedOutFromEvents = $InputObject.GroupBySource()
            # was Select-CLIDialogObject
            $aSelectedEvents = Select-CLIDialogObjectInArray -Object $aLockedOutFromEvents -MultiSelect -SelectedColumns @("Name", "Count", "Last Event") -SelectedObjectsUniqueProperty "Name"
            if ($aSelectedEvents.Type -eq "Value") {
                $aComputerName = $aSelectedEvents.Value.Name
                $hSessions = Connect-MultiplePSSessions -ComputerName $aComputerName
                foreach ($sSession in $hSessions.Keys) {
                    $oSession = $hSessions.$sSession
                    $bResult = Stop-RDSSession -Session $oSession -User $InputObject.User -Wait -Force
                    if ($bResult) {
                        Show-ShortMessage -Message "Logoff successful for $($InputObject.User."msds-principalname") on $($oSession.ComputerName)" -MessageColor Green -NoPause
                    } else {
                        Show-ShortMessage -Message "Logoff error for $($InputObject.User."msds-principalname") on $($oSession.ComputerName)" -MessageColor Red -SeparatorColor White -NoPause
                    }
                }
                Invoke-Pause -ReplaceByEmptyLine
            }
        }
        default {
            $InputObject | Out-Host
        }
    }
}