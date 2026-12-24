function Show-EPOComputerOtherInfo {
    Param(
        [Parameter(Mandatory)]
        [object]$EPOComputer
    )
    while ($true) {
        $aEPOComputerOtherInfo = Get-EPOComputerOtherInfo -Computer $EPOComputer | Select-Object -Property "Type", "Connection Name", "Value"
        $sComputerName = if ($EPOComputer -is [string]) { $EPOComputer } else { $EPOComputer."EPOLeafNode.NodeName" }
        $sDialogTitle = $sComputerName + " (EPOSystem)"
        # was Select-CLIDialogObject
        $oDialogResult = Select-CLIDialogObjectInArray -Object $aEPOComputerOtherInfo -SelectHeaderMessage $sDialogTitle -HeaderTextInSeparator -AddDefaultMenu
        if ($oDialogResult.Type -eq "Action") {
            if ($oDialogResult.Action -eq "Exit") {
                return $oDialogResult
            } elseif ($oDialogResult.Action -eq "Back") {
                return
            } elseif ($oDialogResult.Action -eq "Other") {
                # Scriptblock menu item from the default menu (Search / Advanced
                # menu): its return value is the inner navigation result. Propagate
                # an Exit upward; otherwise fall through to redisplay this screen.
                $oInnerResult = $oDialogResult.Value
                if (($oInnerResult.Type -eq "Action") -and ($oInnerResult.Action -eq "Exit")) {
                    return $oInnerResult
                }
            }
        } else {
            $oDialogResult = if ($oDialogResult.Value.Type -eq "User") {
                Show-CLIDialogObject (Get-ADUser -Identity $oDialogResult.Value.Value)
            } else {
                Show-CLIDialogObject $oDialogResult.Value.Value
            }
            if ($oDialogResult.Type -eq "Action") {
                if ($oDialogResult.Action -eq "Exit") {
                    return $oDialogResult
                }   
            }
        }    
    }
}
