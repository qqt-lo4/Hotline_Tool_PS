function Get-ADUser-ManagedUsers_ObjectContent {
    Param (
        [Parameter(Mandatory, Position = 0)]
        [object]$User
    )
    $aDirectReports = Get-ADObjectListProperty -ADObject $User -Property "directreports" -AdditionalProperties "msds-principalname"
    $aDirectReports = $aDirectReports | Sort-Object @("givenname", "sn")
    $hResult = @{
        PropertyName = "directreports"
        Properties = @(
            @{l = "First Name" ; e = {$_.givenname }}
            @{l = "Last Name" ; e = {$_.sn }}
            @{l = "Company" ; e = {$_.company }}
            @{l = "Enabled"; e = {Test-ADObjectEnabled $_}}
            @{l = "Description"; e = {$_.description}; AutoWidth = $true}
        )
        Value = $aDirectReports
        EmptyMessage = "User does not manage other users"
        FriendlyPropertyName = "Managed Users"
    }
    return $hResult
}
