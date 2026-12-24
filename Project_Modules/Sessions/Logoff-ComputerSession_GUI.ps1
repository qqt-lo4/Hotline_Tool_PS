function Logoff-ComputerSession_GUI {
    Param(
        [Parameter(Mandatory, Position = 0)]
        [object]$ComputerSession
    )
    $oCredential = if ($ComputerSession.Credential) {
        $ComputerSession.Credential
    } else {
        $oPSCredDialogResult = Read-CLIDialogConnectionInfo -Server -Credential -ConnectionInfo $Global:PSCred -AskInForm -DefaultServer $ComputerSession.ComputerName -AddCancel
        if ($oPSCredDialogResult.PSTypeNames[0] -eq "DialogResult.Action.Cancel") {
            Write-host "Authentication canceled"
            return New-DialogResultAction "Cancel"
        }
        $Global:PSCred = $oPSCredDialogResult.Value    
    }
    try {
        Stop-RDSSession -ComputerName $ComputerSession.ComputerName -Credential $oCredential -SessionId $ComputerSession.SessionId | Out-Null
        Show-ShortMessage -Message "Logoff sucessful for $($ComputerSession.UserName) on $($ComputerSession.ComputerName)" -MessageColor Green -SeparatorColor Blue
    } catch {
        Show-ShortMessage -Message $_.ToString() -MessageColor Red -SeparatorColor White
    }
    return New-DialogResultAction -Action "Refresh"
}
