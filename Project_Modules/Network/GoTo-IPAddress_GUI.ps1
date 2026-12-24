function GoTo-IPAddress_GUI {
    Param(
        [Parameter(Mandatory, Position = 0)]
        [object]$InputObject
    )
    function Resolve-ComputerIP {
        Param(
            [Parameter(Mandatory, ValueFromPipeline, Position = 0)]
            [object]$Computer
        )
        return (Resolve-DnsName $Computer.name -Type A).IPAddress
    }
    $aIP = Resolve-ComputerIP $InputObject
    switch ($InputObject.PSTypeNames[0]) {
        "ADcomputer" {
            if (($null -eq $aIP) -or ($aIP.Count -eq 0)) {
                Show-ShortMessage "Unknown IP address for $($InputObject.name)" -MessageColor Yellow -SeparatorColor White
            } elseif ($aIP.Count -eq 1) {
                $oIP = New-IPv4Object $aIP.ToString()
                Show-CLIDialogObject $oIP
            } else {
                $aDialogLines = @()
                $aDialogLines += New-CLIDialogSeparator -AutoLength -Text "IP Address of $($InputObject.name)"
                foreach ($oIP in $aIP) {
                    $aDialogLines += New-CLIDialogButton -Text $oIP.ToString() -Object (New-IPv4Object $oIP) -AddNewLine
                }
                $aDialogLines += New-CLIDialogSeparator -AutoLength
                $aDialogLines += Get-GoTo_ProjectMenu
                $fFunctionOnValue = Get-Function "Show-CLIDialogObject"
                return Invoke-CLIDialog -InputObject $aDialogLines -Execute -FunctionToRunOnValue $fFunctionOnValue
            }
        }
        default {
            throw "Unsupported object type"
        }
    }
}