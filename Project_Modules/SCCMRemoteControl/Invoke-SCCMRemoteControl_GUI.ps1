function Invoke-SCCMRemoteControl_GUI {
    Param(
        [Parameter(Mandatory, Position = 0)]
        [object]$Computer,
        [string]$SCCMRCPath = "C:\Program Files (x86)\Configuration Manager\Console\bin\i386\CmRcViewer.exe"
    )
    Begin {
        $sComputer = if ($Computer -is [string]) {
            if (Resolve-DnsName $Computer) {
                $Computer
            } else {
                Write-Host "IP not found for $Computer" -ForegroundColor DarkYellow
                $oIP = Read-CLIDialogIP -Header "Please enter the IP of $Computer" -AllowEmpty -MaskForbidden
                $oIP
            }
        } else {
            $Computer.name
        }
    }
    Process {
        if ($sComputer -ne "") {
            &$SCCMRCPath $sComputer
        }
    }
}
