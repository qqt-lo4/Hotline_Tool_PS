function Get-ADUser_NoProperties {
    return $null
}
Set-Alias "Get-ADUser-MemberOf_ObjectProperties" "Get-ADUser_NoProperties"
Set-Alias "Get-ADUser-Manager_ObjectProperties" "Get-ADUser_NoProperties"
Set-Alias "Get-ADUser-ManagedUsers_ObjectProperties" "Get-ADUser_NoProperties"
Set-Alias "Get-ADUser-ManagedObjects_ObjectProperties" "Get-ADUser_NoProperties"

