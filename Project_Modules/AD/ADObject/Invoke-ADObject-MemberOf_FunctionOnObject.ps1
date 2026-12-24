function Invoke-ADObject-MemberOf_FunctionOnObject {
    Param(
        [Parameter(Mandatory, Position = 0)]
        [object]$ADObject
    )
    $oADObject = Get-ADObject -Identity $ADObject.distinguishedName
    Show-CLIDialogObject $oADObject
}
Set-Alias "Invoke-ADComputer-MemberOf_FunctionOnObject" "Invoke-ADObject-MemberOf_FunctionOnObject"
Set-Alias "Invoke-ADGroup-MemberOf_FunctionOnObject" "Invoke-ADObject-MemberOf_FunctionOnObject"
Set-Alias "Invoke-ADUser-MemberOf_FunctionOnObject" "Invoke-ADObject-MemberOf_FunctionOnObject"
