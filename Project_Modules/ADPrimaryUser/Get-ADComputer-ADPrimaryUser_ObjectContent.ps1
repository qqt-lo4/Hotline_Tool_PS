function Get-ADComputer-ADPrimaryUser_ObjectContent {
    Param (
        [Parameter(Mandatory, Position = 0)]
        [object]$Computer
    )
    $aUsers = Get-ADPrimaryComputerLink -ADObject $Computer `
                                    -AdditionalProperties @('msds-principalname')
    return @{
        PropertyName = "ADPrimaryUser"
        Properties = @(
            @{ l = "Principal Name"; e = { $_."msds-principalname" } }
            @{ l = "First Name"; e = { $_.givenname } }
            @{ l = "Last Name"; e = { $_.sn } }
            @{ l = "Enabled"; e = { Test-ADObjectEnabled $_ } }
        )
        Value = $aUsers
        EmptyMessage = "Computer has no primary user in AD"
        FriendlyPropertyName = "AD Primary Users"
    }
}
