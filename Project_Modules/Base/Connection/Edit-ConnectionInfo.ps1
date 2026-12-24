function Edit-ConnectionInfo {
    Param(
        [Parameter(Mandatory, Position = 0)]
        [string]$Name
    )
    if ($Name -in $Global:ConnectionInfo.Keys) {
        $sHeader = "Please change connection info for $Name`:"
        $oConnectionInfo = Edit-Hashtable $Global:ConnectionInfo.$Name -HeaderQuestion $sHeader
        if ($oConnectionInfo) {
            $Global:ConnectionInfo.$Name = $oConnectionInfo
        }
        $f = Get-Function "Connect-$Name`_ProjectAPI"
        if ($f) {
            . $f
        }
    } else {
        throw "Connection info does not exist"
    }
}
