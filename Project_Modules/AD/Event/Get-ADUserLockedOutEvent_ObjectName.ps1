function Get-ADUserLockedOutEvent_ObjectName {
    Param(
        [Parameter(Mandatory, Position = 0)]
        [object]$ADUserLockedOutEvent
    )
    return "$($ADUserLockedOutEvent.Event.EventData.TargetUserName) on $($ADUserLockedOutEvent.Event.EventData.TargetDomainName)"
}