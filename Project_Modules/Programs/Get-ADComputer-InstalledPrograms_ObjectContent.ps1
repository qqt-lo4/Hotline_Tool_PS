function Get-ADComputer-InstalledPrograms_ObjectContent {
    Param (
        [Parameter(Mandatory, Position = 0)]
        [object]$Computer
    )
    $sComputerName = (Get-HotlineToolObjectName $Computer)
    $oPSCredDialogResult = Read-CLIDialogConnectionInfo -Server -Credential -ConnectionInfo $Global:PSCred -AskInForm -DefaultServer $sComputerName -AddCancel
    if ($oPSCredDialogResult.PSTypeNames[0] -eq "DialogResult.Action.Cancel") {
        Write-host "Authentication canceled"
        return New-DialogResultAction "Cancel"
    }
    $Global:PSCred = $oPSCredDialogResult
    $hResult = @{
        PropertyName = "InstalledPrograms"
        Properties = @(
            @{l = "Name" ; e = { $_.Name }}
            @{l = "Publisher" ; e = { $_.Publisher }}
            @{l = "Version" ; e = { $_.Version }}
            @{l = "InstallDate" ; e = { $_.InstallDate }}
        )
        Value = Get-InstalledPrograms -ComputerName $sComputerName -Credential $Global:PSCred.GetCredential() -ProgramAndFeatures -Flat -IncludeAppx | Sort-Object -Property Name
        EmptyMessage = "No installed programs"
        FriendlyPropertyName = "Installed Programs"
        # Selecting a program opens it in the generic "All Info" view (flat object ->
        # all properties). Space kept for the title bar; the engine compacts it to
        # "AllInfo" to resolve the function. No per-type Invoke-...FunctionOnObject needed.
        OnSelectFunction = "All Info"
    }
    return $hResult
}
