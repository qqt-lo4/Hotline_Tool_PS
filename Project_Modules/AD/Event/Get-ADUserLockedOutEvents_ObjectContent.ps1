function Get-ADUserLockedOutEvents_ObjectContent {
    Param(
        [Parameter(Mandatory, Position = 0)]
        [object]$ADUserLockedOutEvents
    )
    $hResult = @{
        PropertyName = "Events"
        Properties = @(
            @{l = "Date Time"; e = {$_.DateTime}}
            @{l = "Lockout from" ; e = { $_.CallerComputerName }}
            @{l = "DC"; e = { $_.DC }}
        )
        Value = $ADUserLockedOutEvents.Events
    }
    return $hResult
}