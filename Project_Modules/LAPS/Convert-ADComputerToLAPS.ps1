function Convert-ADComputerToLAPS {
    Param(
        [Parameter(Mandatory, Position = 0)]
        [object]$Object
    )
    if ("LAPS" -in $Global:ConnectionInfo.Keys) {
        $oCred = New-Object System.Management.Automation.PSCredential ($Global:ConnectionInfo.LAPS.Username, $Global:ConnectionInfo.LAPS.Password)
        return Get-ADComputerLAPS $Object $oCred
    } else {
        return Get-ADComputerLAPS $Object
    }
}
