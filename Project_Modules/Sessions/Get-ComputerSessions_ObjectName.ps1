function Get-ComputerSessions_ObjectName {
    Param (
        [Parameter(Mandatory, Position = 0)]
        [object]$ComputerSessions
    )
    return $ComputerSessions.Computer.Name
}
