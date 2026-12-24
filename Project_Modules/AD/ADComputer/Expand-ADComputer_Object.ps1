function Expand-ADComputer_Object {
    Param(
        [Parameter(Mandatory, Position = 0)]
        [object]$Computer
    )
    Expand-ComputerIPInfo $Computer
}
