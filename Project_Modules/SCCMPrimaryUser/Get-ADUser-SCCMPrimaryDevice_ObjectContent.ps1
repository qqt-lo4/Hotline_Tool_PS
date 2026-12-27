function Get-ADUser-SCCMPrimaryDevice_ObjectContent {
    Param (
        [Parameter(Mandatory, Position = 0)]
        [object]$User
    )
    if ($null -eq $User."msds-principalname") {
        Add-ADObjectProperties -ADObject $User -Properties @("msds-principalname")
    }
    $aPrimaryDevices = Get-PrimaryDevice -SCCMAPI $Global:SCCMAPI -DomainUser $User."msds-principalname"
    $aPrimaryComputers = @()
    foreach ($c in $aPrimaryDevices.Machine) {
        $oNewComputer = Get-ADObject -Computer -Identity $c
        $oPrimaryDevice = ($aPrimaryDevices | Where-Object { $_.Machine -eq $c })
        $oNewComputer | Add-Member -NotePropertyName "IsActive" -NotePropertyValue $oPrimaryDevice.Active
        $aPrimaryComputers += $oNewComputer
    }    
    $hResult = @{
        PropertyName = "SCCMPrimaryDevice"
        Properties = @(
            @{l="Name"; e={$_.name}}
            @{l="Operating System";e={$_.operatingsystem}}
            @{l="Is Active"; e={$_.IsActive}}
        )
        Value = $aPrimaryComputers
        EmptyMessage = "User has no primary devices"
        FriendlyPropertyName = "SCCM Primary Device"
    }
    return $hResult
}
