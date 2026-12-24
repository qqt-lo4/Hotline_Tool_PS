function Invoke-McAfeeAgentSetCustomProperty_GUI {
    Param(
        [Parameter(Mandatory, Position = 0)]
        [object]$Computer
    )
    Begin {
        $sComputerName = Get-HotlineToolObjectName $Computer
        function Get-McAfeeRemoteCode_SetCustomProps {
            Param(
                [Parameter(Mandatory, Position = 0)]
                [object]$Hashtable
            )
            $aFunctions = @()
            $aFunctions += ${Function:Invoke-Process}.Ast.Extent.Text
            $aFunctions += ${Function:Get-McAfeeAgentLocation}.Ast.Extent.Text
            $aFunctions += ${Function:Get-ApplicationUninstallRegKey}.Ast.Extent.Text
            $aFunctions += ${Function:Get-InstalledProgramPath}.Ast.Extent.Text
            $aFunctions += ${Function:Invoke-cmdagent}.Ast.Extent.Text
            $aFunctions += ${Function:Set-McAfeeAgentCustomProperty}.Ast.Extent.Text
            $sScriptText = $aFunctions -join "`n`n"
            $sScriptText += "`n`n"
            #$sScriptText += "[System.Console]::OutputEncoding`n"
            #$sScriptText += "[System.Console]::OutputEncoding = New-Object System.Text.UTF8Encoding`n"
            #$sScriptText += "[System.Console]::OutputEncoding`n"
            $sScriptText += "`$agentInstallPath = Get-McAfeeAgentLocation`n"
            $sScriptText += ConvertTo-ScriptBlock -Hashtable $Hashtable -HashtableName "Hashtable"
            $sScriptText += "`n"
            $sScriptText += "Set-McAfeeAgentCustomProperty @Hashtable -agentInstallPath `$agentInstallPath`n"
            $sScriptText += "Invoke-cmdagent -agentInstallPath `$agentInstallPath -arguments ""-p""`n"
            $sScriptText += "Invoke-cmdagent -agentInstallPath `$agentInstallPath -arguments ""-c""`n"
            $sScriptText += "Invoke-cmdagent -agentInstallPath `$agentInstallPath -arguments ""-f""`n"
            $sScriptText += "Invoke-cmdagent -agentInstallPath `$agentInstallPath -arguments ""-e""`n"
            return $sScriptText
        }
    }
    Process {
        $oCustomProperties = Get-EPOSystemCustomProperties -Name $sComputerName | Select-Object -Property EPOComputerProperties.UserProperty*
        $hProp = [ordered]@{}
        foreach ($k in $oCustomProperties.PSObject.Properties.Name) {
            $sIndex = $k.Substring($k.Length - 1)
            $hProp."prop$sIndex" = $oCustomProperties."EPOComputerProperties.UserProperty$sIndex"
        }
        $hResult = Edit-Hashtable -Hashtable $hProp -HeaderQuestion "Edit custom properties of $sComputerName" -HeaderQuestionColor Blue -FooterMessageColor Blue
        # Test both hashtable are the same
        $bSame = $true
        foreach ($p in $hResult.Keys) {
            if ($hResult[$p] -ne $hProp[$p]) {
                $bSame = $false
            }
        }
        # if both hashtable are different, run maconfig remotely
        if (-not $bSame) {
            Write-Host "Properties changed"
            $Global:RemoteComputerCred = Read-CLIDialogCredential -Credential $Global:RemoteComputerCred -EnterCredQuestion "Please enter administrative accouint to connect to $sComputerName"
            if ($Global:RemoteComputerCred) {
                Write-Host "Calling remote agent to update properties"
            }
            $oScriptBlock = [ScriptBlock]::Create((Get-McAfeeRemoteCode_SetCustomProps -Hashtable $hResult))
            $aCommandResults = Invoke-CommandAs -ComputerName $sComputerName -Credential $Global:RemoteComputerCred -ScriptBlock $oScriptBlock -AsSystem
            $aExitCode = $aCommandResults.ExitCode | Select-Object -Unique
            if (($aExitCode.Count -eq 1) -and ($aExitCode -eq 0)) {
                Write-Host "Operation done successfully" -ForegroundColor Green
            } else {
                Write-Host "Something went wrong. Output of commands below:" -ForegroundColor Red
                foreach ($oCommand in $aCommandResults) {
                    if ($oCommand.StdOut.Trim() -ne "") {
                        Write-Host $oCommand.StdErr.Trim()
                    }
                    if ($oCommand.StdErr.Trim() -ne "") {
                        Write-Host $oCommand.StdErr.Trim()
                    }
                }
            }
            Invoke-Pause -MessageColor Blue
            Write-Host ""
            return New-DialogResultAction -Action "Refresh"
        }
        #return $hResult
    }
}

