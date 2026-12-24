function Get-ADGroup-member_ObjectContent {
    Param(
        [Parameter(Mandatory, Position = 0)]
        [object]$Group
    )
    $aValue = Get-ADObjectListProperty -ADObject $Group -Property "member" -ADObjectProperties @("name", "msds-principalname", "objectclass", "description", "useraccountcontrol", "distinguishedName") -UseGlobalCatalog
    $aValue = $aValue | Sort-Object @("name")
    #$aValue | Expand-UserLogonInfo | Out-Null
    $hResult = @{
        PropertyName = "member"
        Properties = @(
            @{l = "Name"        ; e = {$_.name}},
            @{l = "Domain"      ; e = {$_.'msds-principalname'.Split("\")[0]}},
            @{l = "Type"        ; e = {$_.objectclass}},
            @{
                l = "Description"
                e = {$_.description}
                AutoWidth = $true
            },
            @{l = "Enabled"     ; e = {
                try {
                    Test-ADObjectEnabled $_
                } catch {
                    ""
                }
            }}
        )
        Value = $aValue
        EmptyMessage = "There is no member in this group"
        FriendlyPropertyName = "Members"
    }
    return $hResult
}