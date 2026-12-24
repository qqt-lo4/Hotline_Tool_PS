function Get-ComputerSessions_ObjectContent {
    Param (
        [Parameter(Mandatory, Position = 0)]
        [object]$ComputerSessions
    )
    $hResult = @{
        PropertyName = "Sessions"
        Properties = @(
            @{l = "Session" ; e = { $_.SessionName }}
            @{l = "User" ; e = { $_.Username }}
            @{l = "ID" ; e = { $_.SessionId }}
            @{l = "State" ; e = { $_.State }}
            @{l = "IP" ; e = { $_.IP }}
        )
        Value = $ComputerSessions.Sessions
        EmptyMessage = "No opened sessions"
        FriendlyPropertyName = "Opened sessions"
    }
    return $hResult
}
