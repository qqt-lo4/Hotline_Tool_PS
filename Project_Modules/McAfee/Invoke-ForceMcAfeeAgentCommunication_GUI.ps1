function Invoke-ForceMcAfeeAgentCommunication_GUI {
    Param(
        [Parameter(Mandatory, Position = 0)]
        [Object]$Computer
    )
    Begin {
        $sComputerName = Get-HotlineToolObjectName $Computer
        function Get-McAfeeRemoteCode_ForceAgentCommunication {
            Param(
                [Parameter(Mandatory, Position = 0)]
                [string]$Argument
            )
            $aFunctions = @()
            $aFunctions += ${Function:Invoke-Process}.Ast.Extent.Text
            $aFunctions += ${Function:Get-McAfeeAgentLocation}.Ast.Extent.Text
            $aFunctions += ${Function:Get-ApplicationUninstallRegKey}.Ast.Extent.Text
            $aFunctions += ${Function:Get-InstalledProgramPath}.Ast.Extent.Text
            $aFunctions += ${Function:Invoke-cmdagent}.Ast.Extent.Text
            $sScriptText = $aFunctions -join "`n`n"
            $sScriptText += "`n`n"
            $sScriptText += "Invoke-cmdagent -arguments ""$Argument""`n"
            return $sScriptText
        }
        function Invoke-cmdagent_GUI {
            Param(
                [Parameter(Mandatory, Position = 0)]
                [string]$Message,
                [Parameter(Mandatory, Position = 1)]
                [string]$CmdAgentArgument,
                [string]$Computer,
                [pscredential]$Credential
            )
            Write-Host $Message -NoNewline
            $oScriptBlock = [ScriptBlock]::Create((Get-McAfeeRemoteCode_ForceAgentCommunication -Argument $CmdAgentArgument))
            $oCommandResults = Invoke-CommandAs -ComputerName $Computer -Credential $Credential -ScriptBlock $oScriptBlock -AsSystem
            Write-Host " : " -NoNewline
            if ($oCommandResults.ExitCode -eq 0) {
                Write-Host "OK" -ForegroundColor Green
            } else {
                Write-Host "Failure" -ForegroundColor Red
                Write-Host "Reason:"
                $aStdOut = $oCommandResults.StdOut -split "`n"
                foreach ($sLine in $aStdOut) {
                    if ($sLine.Trim() -ne "") {
                        Write-Host $sLine
                    }
                }
                $aStdErr = $oCommandResults.StdErr -split "`n"
                foreach ($sLine in $aStdErr) {
                    if ($sLine.Trim() -ne "") {
                        Write-Host $sLine
                    }                    
                }
            }
            return $oCommandResults
        }
    }
    Process {
        $Global:RemoteComputerCred = Read-CLIDialogCredential -Credential $Global:RemoteComputerCred -EnterCredQuestion "Please enter administrative account to connect to $sComputerName"
        if ($Global:RemoteComputerCred) {
            Write-Host "Force McAfee Agent communication"
            $iFailedCommands = 0
            $c = Invoke-cmdagent_GUI -Message " - Collect and send properties" -CmdAgentArgument "-p" -Computer $sComputerName -Credential $Global:RemoteComputerCred
            if ($c.ExitCode -ne 0) { $iFailedCommands++ }
            $c = Invoke-cmdagent_GUI -Message " - Check for new policies" -CmdAgentArgument "-c" -Computer $sComputerName -Credential $Global:RemoteComputerCred
            if ($c.ExitCode -ne 0) { $iFailedCommands++ }
            $c = Invoke-cmdagent_GUI -Message " - Send events" -CmdAgentArgument "-f" -Computer $sComputerName -Credential $Global:RemoteComputerCred
            if ($c.ExitCode -ne 0) { $iFailedCommands++ }
            $c = Invoke-cmdagent_GUI -Message " - Enforce policies locally" -CmdAgentArgument "-e" -Computer $sComputerName -Credential $Global:RemoteComputerCred
            if ($c.ExitCode -ne 0) { $iFailedCommands++ }
            if ($iFailedCommands -eq 0) {
                Write-Host "Operation done successfully" -ForegroundColor Green
            } elseif ($iFailedCommands -eq 4) {
                Write-Host "Operation failed" -ForegroundColor Red
            } else {
                Write-Host "Operation failed for some commands" -ForegroundColor Red
            }
        }
        Invoke-Pause -MessageColor Blue
        Write-Host ""
        return New-DialogResultAction -Action "Refresh"
    }
}
