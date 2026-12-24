function Get-ADUser-ManagedObjects_ObjectContent {
    Param (
        [Parameter(Mandatory, Position = 0)]
        [object]$User
    )
    $aManagedObjects = Get-ADObjectListProperty -ADObject $User -Property "managedobjects" -AdditionalProperties "msds-principalname"
    $aManagedObjects = $aManagedObjects | Sort-Object -Property "name"
    $hResult = @{
        PropertyName = "managedobjects"
        Properties = @(
            "Name",
            @{l="Domain"; e={$_.'msds-principalname'.Split("\")[0]}},
            @{l="Type";e={$_.objectclass}},
            @{
                l = "Description"
                e = {$_.description}
                AutoWidth = $true
            }
        )
        Value = $aManagedObjects
        EmptyMessage = "User does not have managed objects"
        FriendlyPropertyName = "Managed Objects"
    }
    return $hResult
}
