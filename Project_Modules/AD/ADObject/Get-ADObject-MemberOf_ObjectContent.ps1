function Get-ADObject-MemberOf_ObjectContent {
    Param (
        [Parameter(Mandatory, Position = 0)]
        [object]$Object
    )
    $aValue = Get-ADObjectListProperty -ADObject $Object -Property "memberof" -ADObjectProperties @("name", "msds-principalname", "objectclass", "description", "distinguishedName") -UseGlobalCatalog
    $aValue = $aValue | Sort-Object -Property "name"
    $hResult = @{
        PropertyName = "memberof"
        Properties = @(
            @{l = "Name"        ; e = {$_.name}},
            @{l = "Domain"      ; e = {$_.'msds-principalname'.Split("\")[0]}},
            @{l = "Type"        ; e = {$_.objectclass}},
            @{
                l = "Description"
                e = {$_.description}
                AutoWidth = $true
            }
        )
        Value = $aValue
    }
    return $hResult
}
Set-Alias -Name "Get-ADUser-MemberOf_ObjectContent" -Value "Get-ADObject-MemberOf_ObjectContent"
Set-Alias -Name "Get-ADComputer-MemberOf_ObjectContent" -Value "Get-ADObject-MemberOf_ObjectContent"
Set-Alias -Name "Get-ADGroup-MemberOf_ObjectContent" -Value "Get-ADObject-MemberOf_ObjectContent"
