function Get-CheckPointEPSOnPrem_ObjectName {
    Param(
        [Parameter(Mandatory, Position = 0)]
        [object]$Object
    )
    return $Object.computerName
}
