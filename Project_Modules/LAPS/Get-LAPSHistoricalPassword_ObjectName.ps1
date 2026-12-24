function Get-LAPSHistoricalPassword_ObjectName {
    Param(
        [Parameter(Mandatory, Position = 0)]
        [object]$Object
    )
    return $Object.ComputerName
}
