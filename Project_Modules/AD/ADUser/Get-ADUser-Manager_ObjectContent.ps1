function Get-ADUser-Manager_ObjectContent {
    Param (
        [Parameter(Mandatory, Position = 0)]
        [object]$User
    )
    $User | Add-ADObjectProperties -Properties @("objectclass", "manager", "useraccountcontrol", "distinguishedName") | Out-Null
    $oValue = if ($User.manager) {
        Get-ADObject -Identity $User.manager -Strict
    } else {
        $null
    }
    $hResult = @{
        PropertyName = "manager"
        Properties = @(
            @{l = "First Name" ; e = {$_.givenname }}
            @{l = "Last Name" ; e = {$_.sn }}
            @{l = "Company" ; e = {$_.company }}
            @{l = "Enabled"     ; e = {
                try {
                    Test-ADObjectEnabled $_
                } catch {
                    ""
                }
            }}
        )
        Value = $oValue
        EmptyMessage = "User has no manager"
        FriendlyPropertyName = "Manager"
    }
    return $hResult
}
