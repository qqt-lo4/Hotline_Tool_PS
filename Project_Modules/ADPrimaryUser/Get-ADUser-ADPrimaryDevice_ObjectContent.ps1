function Get-ADUser-ADPrimaryDevice_ObjectContent {
    Param (
        [Parameter(Mandatory, Position = 0)]
        [object]$User
    )
    $aComputers = Get-ADPrimaryComputerLink -ADObject $User `
                                        -AdditionalProperties @('operatingsystem', 'description')
    return @{
        PropertyName = "ADPrimaryDevice"
        Properties = @(
            @{ l = "Name"; e = { $_.name } }
            @{ l = "Operating System"; e = { $_.operatingsystem } }
            @{ l = "Enabled"; e = { Test-ADObjectEnabled $_ } }
            @{ l = "Description"; e = { $_.description }; AutoWidth = $true }
        )
        Value = $aComputers
        EmptyMessage = "User has no primary computer in AD"
        FriendlyPropertyName = "AD Primary Devices"
    }
}
