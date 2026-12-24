function Invoke-Nmap_GUI {
    Param(
        [Parameter(Mandatory, Position = 0)]
        [object]$SelectedObject,
        [Parameter(ParameterSetName = "InstenseScan")]
        [switch]$IntenseScan,
        [Parameter(ParameterSetName = "InstenseScanPlusUDP")]
        [switch]$IntenseScanPlusUDP,
        [Parameter(ParameterSetName = "InstenseScanAllTCP")]
        [switch]$IntenseScanAllTCP,
        [Parameter(ParameterSetName = "InstenseScanNoPing")]
        [switch]$IntenseScanNoPing,
        [Parameter(ParameterSetName = "PingScan")]
        [switch]$PingScan,
        [Parameter(ParameterSetName = "QuickScan")]
        [switch]$QuickScan,
        [Parameter(ParameterSetName = "QuickScanPlus")]
        [switch]$QuickScanPlus,
        [Parameter(ParameterSetName = "QuickTraceroute")]
        [switch]$QuickTraceroute,
        [Parameter(ParameterSetName = "RegularScan")]
        [switch]$RegularScan,
        [Parameter(ParameterSetName = "SlowComprehensiveScan")]
        [switch]$SlowComprehensiveScan
    )
    $PSBoundParameters.Remove("SelectedObject") | Out-Null
    Start-Nmap @PSBoundParameters -Target $SelectedObject.ToString() | Out-Null
    Show-ShortMessage -Message "Running nmap"
}
