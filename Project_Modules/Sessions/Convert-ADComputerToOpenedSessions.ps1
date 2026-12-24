function Convert-ADComputerToOpenedSessions {
    Param(
        [Parameter(Mandatory, Position = 0)]
        [object]$ADComputer
    )
    $sComputerName = (Get-HotlineToolObjectName $ADComputer)
    $oPSCredDialogResult = Read-CLIDialogConnectionInfo -Server -Credential -ConnectionInfo $Global:PSCred -AskInForm -DefaultServer $sComputerName -AddCancel
    if ($oPSCredDialogResult.PSTypeNames[0] -eq "DialogResult.Action.Cancel") {
        Write-host "Authentication canceled"
        return New-DialogResultAction "Cancel"
    }
    $oCredential = $oPSCredDialogResult.Value.GetCredential()
    $aSessions = Get-ComputerSession -ComputerName $sComputerName -Credential $oCredential
    foreach ($oSession in $aSessions) {
        $oSession | Add-Member -NotePropertyName "Credential" -NotePropertyValue $oCredential
    }
    $hResult = @{
        Computer = $ADComputer
        Sessions = $aSessions
        Credential = $oCredential
    }
    $hResult.PSTypeNames.Insert(0, "Computer Sessions")
    $hResult | Add-Member -MemberType ScriptMethod -Name "Refresh" -Value {
        $sComputerName = (Get-HotlineToolObjectName $this.Computer)
        $aSessions = Get-ComputerSession -ComputerName $sComputerName -Credential $this.Credential
        foreach ($oSession in $aSessions) {
            $oSession | Add-Member -NotePropertyName "Credential" -NotePropertyValue $this.Credential
        }
        $this.Sessions = $aSessions
    }
    return $hResult
}