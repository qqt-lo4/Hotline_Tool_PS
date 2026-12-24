function Get-ComputerSession_ObjectName {
    Param(
        [Parameter(Mandatory, Position = 0)]
        [object]$ComputerSession
    )
    $sResult = "Session "
    $sResult += if ($ComputerSession.Username) {
        $ComputerSession.Username
    } else {
        $ComputerSession.SessionName
    }
    $sResult += " on $($ComputerSession.ComputerName)"
    return $sResult
}