function Get-NetworkMaskChanged_ObjectContent {
    Param (
        [Parameter(Mandatory, Position = 0)]
        [object]$NetworkMaskChanged
    )
    $hResult = @{
        PropertyName = "NetworkAfter"
        Properties = @(
            @{N = "Network";      E = {$_.Network.ToString()}}
            @{N = "Mask";         E = {$_.Mask.ToString() + " (/" + $_.Mask.GetMaskLength() + ")"}}
            @{N = "First";        E = {$_.First.ToString()}}
            @{N = "Last";         E = {$_.Last.ToString()}}
            @{N = "Hosts" ;       E = {$_.UsableHosts}}
            @{N = "Broadcast";    E = {$_.Broadcast.ToString()}}
        )
        Value = $NetworkMaskChanged.NetworkAfter
        EmptyMessage = "Impossible message"
        FriendlyPropertyName = "Network Mask Changed"
    }
    return $hResult
}
