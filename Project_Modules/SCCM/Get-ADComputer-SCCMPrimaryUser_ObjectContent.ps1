function Get-ADComputer-SCCMPrimaryUser_ObjectContent {
    Param (
        [Parameter(Mandatory, Position = 0)]
        [object]$Computer
    )
    if ($null -eq $Computer."msds-principalname") {
        Add-ADObjectProperties -ADObject $Computer -Properties @("msds-principalname")
    }
    $aPrimaryUsers = Get-PrimaryUser -SCCMAPI $Global:SCCMAPI -Machine $Computer.Name
    $aPrimaryADUsers = @()
    foreach ($u in $aPrimaryUsers.User) {
        $ssUser = Select-String -InputObject $u -Pattern "^(?<server>.+)\\(?<user>.+)$"
        $sUser = ($ssUser.Matches.Groups | Where-Object { $_.name -eq "user" }).Value
        $sServer = ($ssUser.Matches.Groups | Where-Object { $_.name -eq "server" }).Value
        $aPrimaryADUsers += Get-ADObject -User -Identity $sUser -Server $sServer -AdditionalProperties ("msds-principalname")
    }
    $hResult = @{
        PropertyName = "SCCMPrimaryUser"
        Properties = @(
            @{l="Principal Name"; e={$_."msds-principalname"}}
            @{l="First Name";e={$_.givenname}}
            @{l="Last Name"; e={$_.sn}}
        )
        Value = $aPrimaryADUsers
        EmptyMessage = "Computer has no primary user"
        FriendlyPropertyName = "SCCM Primary User"
    }
    return $hResult
}
