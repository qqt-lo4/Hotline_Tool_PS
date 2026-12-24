function Invoke-ADGroup_FunctionOnObject {
    Param(
        [Parameter(Mandatory, Position = 0)]
        [object]$ADObject
    )
    $oADObject = Get-ADObject -Identity $ADObject.distinguishedName
    Show-CLIDialogObject $oADObject
}
