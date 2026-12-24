function Expand-ADComputer-LAPS_Object {
    Param(
        [Parameter(Mandatory, Position = 0)]
        [object]$Computer
    )
    if ("LAPS" -in $Global:ConnectionInfo.Keys) {
        $oCred = New-Object System.Management.Automation.PSCredential ($Global:ConnectionInfo.LAPS.Username, $Global:ConnectionInfo.LAPS.Password)
        Expand-ComputerLAPSInfo -Computer $Computer -Credential $oCred | Out-Null
    } else {
        Expand-ComputerLAPSInfo -Computer $Computer | Out-Null
    }
}
