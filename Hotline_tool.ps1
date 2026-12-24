param(
    # Optional path to a folder of client-specific modules (Custom_Modules).
    # Lets a launcher (e.g. a customer BAT) point the tool at an external custom
    # modules folder. Resolved through Get-ScriptDir -CustomModules.
    [string]$CustomModules
)

$iModulesCount = 16
$i = 0

#region Includes
Write-Progress -Activity "Loading script modules" -Status "PSSomeActiveDirectoryThings" -PercentComplete (($($i++; $i) / $iModulesCount) * 100)
Import-Module $PSScriptRoot\UDF\PSSomeActiveDirectoryThings -Force
Write-Progress -Activity "Loading script modules" -Status "PSSomeAPIThings" -PercentComplete (($($i++; $i) / $iModulesCount) * 100)
Import-Module $PSScriptRoot\UDF\PSSomeAPIThings -Force
Write-Progress -Activity "Loading script modules" -Status "PSSomeAppsThings" -PercentComplete (($($i++; $i) / $iModulesCount) * 100)
Import-Module $PSScriptRoot\UDF\PSSomeAppsThings -Force -WarningAction SilentlyContinue
Write-Progress -Activity "Loading script modules" -Status "PSSomeAuthThings" -PercentComplete (($($i++; $i) / $iModulesCount) * 100)
Import-Module $PSScriptRoot\UDF\PSSomeAuthThings -Force
Write-Progress -Activity "Loading script modules" -Status "PSSomeCheckPointEPMThings" -PercentComplete (($($i++; $i) / $iModulesCount) * 100)
Import-Module $PSScriptRoot\UDF\PSSomeCheckPointEPMThings -Force -WarningAction SilentlyContinue
Write-Progress -Activity "Loading script modules" -Status "PSSomeCoreThings" -PercentComplete (($($i++; $i) / $iModulesCount) * 100)
Import-Module $PSScriptRoot\UDF\PSSomeCoreThings -Force
Write-Progress -Activity "Loading script modules" -Status "PSSomeDataThings" -PercentComplete (($($i++; $i) / $iModulesCount) * 100)
Import-Module $PSScriptRoot\UDF\PSSomeDataThings -Force
Write-Progress -Activity "Loading script modules" -Status "PSSomeEngineThings" -PercentComplete (($($i++; $i) / $iModulesCount) * 100)
Import-Module $PSScriptRoot\UDF\PSSomeEngineThings -Force -WarningAction SilentlyContinue
Write-Progress -Activity "Loading script modules" -Status "PSSomeCLIThings" -PercentComplete (($($i++; $i) / $iModulesCount) * 100)
Import-Module $PSScriptRoot\UDF\PSSomeCLIThings -Force
Write-Progress -Activity "Loading script modules" -Status "PSSomeHPEIMCThings" -PercentComplete (($($i++; $i) / $iModulesCount) * 100)
Import-Module $PSScriptRoot\UDF\PSSomeHPEIMCThings -Force
Write-Progress -Activity "Loading script modules" -Status "PSSomeKnownAppsThings" -PercentComplete (($($i++; $i) / $iModulesCount) * 100)
Import-Module $PSScriptRoot\UDF\PSSomeKnownAppsThings -Force
Write-Progress -Activity "Loading script modules" -Status "PSSomeTrellixThings" -PercentComplete (($($i++; $i) / $iModulesCount) * 100)
Import-Module $PSScriptRoot\UDF\PSSomeTrellixThings -Force -WarningAction SilentlyContinue
Write-Progress -Activity "Loading script modules" -Status "PSSomeNetworkThings" -PercentComplete (($($i++; $i) / $iModulesCount) * 100)
Import-Module $PSScriptRoot\UDF\PSSomeNetworkThings -Force
Write-Progress -Activity "Loading script modules" -Status "PSSomeSCCMThings" -PercentComplete (($($i++; $i) / $iModulesCount) * 100)
Import-Module $PSScriptRoot\UDF\PSSomeSCCMThings -Force
Write-Progress -Activity "Loading script modules" -Status "PSSomeSystemThings" -PercentComplete (($($i++; $i) / $iModulesCount) * 100)
Import-Module $PSScriptRoot\UDF\PSSomeSystemThings -Force -WarningAction SilentlyContinue
Write-Progress -Activity "Loading script modules" -Status "PSSomeSeleniumThings" -PercentComplete (($($i++; $i) / $iModulesCount) * 100)
Import-Module $PSScriptRoot\UDF\PSSomeSeleniumThings -Force

# ----- Configuration (needed before loading the optional project modules) -----
Write-Progress -Activity "Loading script modules" -Status "Configuration"
$Global:Config = Get-UserAndAppScriptConfig
$Global:ConnectionInfo = @{}

# ----- Project modules -----
#   Base is the framework and is always loaded. Every other Project_Modules folder,
# every Custom_Modules folder and every module of the folders listed in the
# CustomModulesPaths config entry, is loaded unless explicitly disabled in
# $Global:Config.Modules (opt-out: a module absent from the config is enabled).
# Not loading a module means its menu buttons are never registered, so its UI
# simply does not appear - this is how a tool (SCCM, Trellix, ...) is gated.
# Project_Modules modules can also be enabled/disabled at runtime from the
# Advanced menu (Invoke-ProjectModuleManager): the choice is saved in the
# Modules section of the domain config file.
Write-Progress -Activity "Loading script modules" -Status "Project modules"
# The menu/property registries are global variables: when the script is run
# again in the same PowerShell session they still hold the previous run's
# entries, including those of a module disabled since. Start from empty
# registries so only the modules loaded below contribute.
Clear-CLIMenuRegistry
Clear-CLIPropertyRegistry
Import-Module $PSScriptRoot\Project_Modules\Base -Force -WarningAction SilentlyContinue

# Imports every enabled module folder found under $Path, and unloads the
# disabled ones still loaded by a previous run in this session.
function Import-ScriptModuleFolder {
    Param(
        [Parameter(Mandatory, Position = 0)]
        [string]$Path,
        [string[]]$Exclude = @()
    )
    Get-ChildItem $Path -Directory |
        Where-Object { $_.Name -notin $Exclude } |
        ForEach-Object {
            if (Test-ScriptModuleEnabled -Name $_.Name) {
                Import-Module $_.FullName -Force -WarningAction SilentlyContinue
            } else {
                $sPath = $_.FullName
                Get-Module -Name $_.Name | Where-Object { $_.ModuleBase.TrimEnd('\') -eq $sPath } | Remove-Module -Force
            }
        }
}

Import-ScriptModuleFolder -Path $PSScriptRoot\Project_Modules -Exclude 'Base'

# Custom modules: the Custom_Modules folder (or the -CustomModules parameter),
# then every folder listed in the CustomModulesPaths config entry (a string or
# an array; environment variables are expanded, relative paths are resolved
# from the script folder).
$sCustomModulesDir = Get-ScriptDir -CustomModules
if (Test-Path $sCustomModulesDir) {
    Import-ScriptModuleFolder -Path $sCustomModulesDir
}
foreach ($sConfigPath in @($Global:Config.CustomModulesPaths)) {
    if ([string]::IsNullOrWhiteSpace($sConfigPath)) { continue }
    $sDir = [System.Environment]::ExpandEnvironmentVariables($sConfigPath)
    if (-not [System.IO.Path]::IsPathRooted($sDir)) {
        $sDir = Join-Path $PSScriptRoot $sDir
    }
    if (Test-Path -Path $sDir -PathType Container) {
        Import-ScriptModuleFolder -Path $sDir
    } else {
        Write-Warning "CustomModulesPaths: folder not found: '$sDir'"
    }
}

Write-Progress -Activity "Loading script modules" -Status "Loading end" -PercentComplete 100 -Completed
#endregion Includes

#region script info
#scriptType=standard
#scriptVersion=2.3
#endregion script info

#region usage
<#This script can be used for hotline users to access AD informations about computers, users and groups
It offers several features:
- Get basic informations about users and computers
- Get reasons why a user can't log
- List default shares a user should have
#>
#endregion usage

#region Release notes
<#1.0: First release of this script
1.1: Added colors
Changed all info to be sorted
Added unlock user option
1.2: 
- config.json created in input folder to put servers names
- also creating user_DOMAIN_LOGIN.json to contain previously used user name
- added SCCM primary user
- changed primary device list to add SCCM agent active state
- added hotfixes to avoid crash when showing all properties
1.3:
- Back action working now
- Added "Display member of"
- Added "Display managed objects"
1.4:
- Added Trellix ePO system info, system protection status, custom properties list
- Optimized huge group listing
2.0: 
- Changed all menus
- Added network and IP management
  --> Calculate network size based on IP and mask
  --> Split network to smaller subnets, or supernet
  --> Added DNS resolution for objects not present in AD
  --> Added whois, putty, mstsc and nmap options
- Added LAPS password expiration change
- Added advanced menu
  --> Added a way to change password when entered passwords were incorrect
- McAfee :
  --> Added client tasks
  --> Added search objects
  --> Added run in browser
  --> Changed last communication and AMCore content date format
- Added installed program
- Added PAExec (psexec alternative that works) and powershell remote
- Improved performances for huge groups or huge DN list (member of)
2.1: 
- Added Windows LAPS
- Added Add/Remove Group Member
- Added Add/Remove object member of
- Removed "Run \\Computer\C$"
- Added Go to IP
- Added remote RDP sessions management
- Solved : IP Object find in trellix On-Prem was throwing errors if no
connection to Trellix was done before
- Added ADUser and ADComputer Enable/Disable
- Added ADUser Account Expiration change
- Added user lockout source management
- Corrected Refresh was not refreshing some properties added by "Add-ADObjectProperties"
- Corrected a bug in Unlock User
2.2:
- Added IMC device lookup
- Added MAC management
- Added RDAC management
2.3: 
- Changed to modules instead of files imported one by one
- Added progress bar
3.0:
- Changed to modules :
 --> menus are loaded dynamically
 --> Modules can be disabled
 --> Allows customization (hotline modules depending on customers)
#>
#endregion Release notes

#region To do
<#
- Connect to remote systems using LAPS
#>
#endregion To do

function Find-SelectedObject {
    param (
        [Parameter(Mandatory, Position = 0)]
        [object[]]$RegexResult
    )
    $oResult = $null
    for ($i = 0; $i -lt $RegexResult.Count; $i++) {
        $oRegexResult = $RegexResult[$i]
        $sFunctionName = "Find-$($oRegexResult.Category)_Object"
        $oFoundObject = Invoke-Expression -Command "$sFunctionName `$oRegexResult"
        if ($oFoundObject) {
            return $oFoundObject
        }
    }
    return $oResult
}

function Get-HotlineToolObjectName {
    Param(
        [Parameter(Mandatory, Position = 0)]
        [object]$Object
    )
    $f = Get-Function "Get-$($Object.PSTypeNames[0])_ObjectName"
    if ($f) {
        $sResult = . $f $Object
        return $sResult
    }
    if ($Object.Name) {
        return $Object.Name
    }
    if ($Object -is [string]) {
        return $Object
    }
    throw "Unsupported object type"
}

function Find-ADObjectIdentity_Object {
    Param(
        [Parameter(Mandatory, Position = 0)]
        [hashtable]$RegexResult,
        [string]$HeaderQuestion = "Please select a user, a computer or a group",
        [int]$ItemsPerPage = 20
    )
    $hGetADOArgs = @{
        Identity = $RegexResult.Identity
    }
    if ($RegexResult.Server) {
        $hGetADOArgs.Server = $RegexResult.Server
    }
    $oOtherMenuItems = Get-GoTo_ProjectMenu
    $oResult = Select-CLIDialogADObject -Computer -User -Group -ItemsPerPage $ItemsPerPage -HeaderQuestion $HeaderQuestion -OtherMenuItems $oOtherMenuItems @hGetADOArgs -NoObjectsMatchingQuery "" -SeparatorColor Blue -HeaderTextInSeparator
    return $oResult
}

function Find-MacAddress_Object {
    Param(
        [Parameter(Mandatory, Position = 0)]
        [hashtable]$RegexResult
    )
    New-MACAddressObject $RegexResult.InputString
}

function Find-IP_Object {
    Param(
        [Parameter(Mandatory, Position = 0)]
        [hashtable]$RegexResult
    )
    $oResult = switch ($RegexResult.Type) {
        "Address" {
            New-IPv4Object ($RegexResult.ipv4only.ToString())
        }
        "Network" {
            New-Networkv4Object ($RegexResult.networkv4.ToString())
        }
        "Range" {
            New-IPv4RangeObject ($RegexResult.ipv4range.ToString())
        }
    }
    return $oResult
}

function Find-DNSObject_Object {
    Param(
        [Parameter(Mandatory, Position = 0)]
        [hashtable]$RegexResult
    )
    $sDNSQuery = if (($RegexResult.Details -is [hashtable]) -or ($RegexResult.Details -is [System.Collections.Specialized.OrderedDictionary])) {
        $RegexResult.Details["0"]
    } else {
        $RegexResult.Details
    }
    return Get-DNSQueryObject -Query $sDNSQuery
}

function Get-DNSQueryObject {
    Param(
        [Parameter(Mandatory, Position = 0)]
        [string]$Query,
        [AllowNull()]
        [Microsoft.DnsClient.Commands.RecordType]$Type = "A_AAAA"
    )
    $hResolveDNSArgs = @{
        Name = $Query
    }
    $sIPRegex = Get-IPRegex -FullLine
    if ($Query -match $sIPRegex) {
        $hResolveDNSArgs.Type = "PTR"
    } else {
        if (($Type -eq "PTR") -and ($Query -match (Get-DNSRegex -FullLine))) {
            $hResolveDNSArgs.Type = "A_AAAA"
        } else {
            $hResolveDNSArgs.Type = $Type
        }        
    }
    Write-Progress -Activity "Running Resolve-DNSName"
    $oDNSResolution = Resolve-DnsName @hResolveDNSArgs -ErrorAction SilentlyContinue
    Write-Progress -Activity "Running Resolve-DNSName" -Completed
    $oDNSResult = $oDNSResolution | Convert-RevolveDNSResult
    return New-DNSObject -Query $Query -QueryType $hResolveDNSArgs.Type -Result $oDNSResult
}

function Invoke-SelectObject {
    Param(
        [Parameter(Mandatory, Position = 0)]
        [string]$InputString
    )
    $oInput = Test-EnteredValue -InputString $InputString
    if ($oInput) {
        $oFoundObject = Find-SelectedObject -RegexResult $oInput
        return $oFoundObject
    } else {
        Write-Host "Entered value does not match any format" -ForegroundColor Yellow
        Write-Host ""
    }
}

function Test-EnteredValue {
    Param(
        [Parameter(Mandatory, Position = 0)]
        [string]$InputString
    )
    $aResult = @()
    $t = Test-StringIsMacAddress -InputString $InputString
    if ($t) { $aResult += $t }
    $t = Test-StringIsIP -InputString $InputString
    if ($t) { $aResult += $t }
    $t = Test-StringIsADObjectIdentity -InputString $InputString
    if ($t) { $aResult += $t }
    $t = Test-StringIsDNSName -InputString $InputString
    if ($t) { $aResult += $t }
    return $aResult
}

function Invoke-SearchDialog {
    Param(
        [switch]$BackForbidden
    )

    $sHeader = "Please select a user, a computer or a group"
    $oSpace = New-CLIDialogSpace -Length ($sHeader.Length + 2)
    $oButtonAdvancedMenu = New-CLIDialogButton -Object { Show-AdvancedMenu } -Text "&Advanced menu"
    $oButtonExit = New-CLIDialogButton -Text "&Exit" -Exit
    $oButtonBack = New-CLIDialogButton -Text "&Back" -Back
    $oSecondRow = if ($BackForbidden) {
        New-CLIDialogObjectsRow -Row @($oSpace, $oButtonAdvancedMenu, $oButtonExit) -Prefix "  " -FocusedPrefix "> "
    } else {
        New-CLIDialogObjectsRow -Row @($oSpace, $oButtonBack, $oButtonAdvancedMenu, $oButtonExit) -Prefix "  " -FocusedPrefix "> "
    }
    $oDialog = New-CLIDialog -ValidateObject (New-CLIDialogButton -Text "OK" -Validate)  -Rows @(
        New-CLIDialogTextBox -Header $sHeader -Prefix "  " -FocusedPrefix "> "
        $oSecondRow
    )
    $hDialogResult = Invoke-CLIDialog -InputObject $oDialog -Execute
    if ($hDialogResult.PSTypeNames[0] -eq "DialogResult.Action.Validate") {
        $hDialogResult.Text = $hDialogResult.DialogResult.Form.Rows[0].Text
        $hDialogResult.Type = "Value"
    }
    return $hDialogResult
}

function Invoke-Search {
    Param(
        [switch]$BackForbidden,
        [string]$InputString
    )
    while ($true) {
        if (-not $BackForbidden) {
            Write-Host ""
        }
        $d = $null
        $sString, $sType = if ($InputString) {
            $InputString, "Value"
        } else {
            $d = Invoke-SearchDialog -BackForbidden:$BackForbidden
            if ($null -ne $d) {
                $d.Text, $d.Type
            } else {
                $null, $null
            }
        }
        if ($sType) {
            Write-Host "" 
            switch ($sType) {
                "Action" {
                    switch ($d.Action) {
                        "Exit" { 
                            if ($BackForbidden) {
                                Exit-ThisScript
                            }
                            return $d    
                        }
                        "Back" {
                            if (-not $BackForbidden) {
                                if ($d.Depth -eq 0) {
                                    $d.Depth += 1
                                    return $d
                                }
                            }
                        }
                    }
                }
                "Value" {
                    if ($sString) {
                        $object = Invoke-SelectObject -InputString $sString
                        if ($object) {
                            $res = if ($object.PSTypeNames[0] -like "DialogResult.Action.*") {
                                $object
                            } else {
                                Show-CLIDialogObject $object
                            }
                            if ($null -ne $res) {
                                if (($res.Type -eq "Action") -and ($res.Action -eq "Exit")) {
                                    if ($BackForbidden) {
                                        Exit-ThisScript
                                    }
                                    return $res
                                } else {
                                    if (-not ((($res.Type -eq "Action") -and ($res.Action -eq "Back")) -and ($BackForbidden))) {
                                        if ($res.Depth -eq 0) {
                                            $res.Depth += 1
                                            return $res
                                        }
                                    }
                                }
                            }    
                        }
                    }
                }
            }
        }
    }
}

function Exit-ThisScript {
    if ($Global:ConnectionInfo.Keys.Count -gt 0) {
        # ---------- Save username in user file ----------
        $hUserResult = @{Apps = @{}}
        foreach ($sApp in $Global:Config.Apps.Keys) {
            if ($Global:Config.Apps.$sApp.Username) {
                $hUserResult.Apps.$sApp = @{
                    Username = $Global:Config.Apps.$sApp.Username
                }
            }
        }
        $sFullPath = "$(Get-ScriptDir -InputDir)\user_$($env:USERDNSDOMAIN)_$($env:USERNAME).json"
        #     Powershell 5 writes files with UTF8 with BOM encoding, but 
        # Powershell 7 writes wth UF8 without BOM encoding. Scripts 
        # may fails when encoded UTF8 without BOM. This allows writing 
        # output script with UTF8 with BOM whatever the powershell version is.
        $sResult = $hUserResult | ConvertTo-Json
        $UTF8WithBomEncoding = New-Object System.Text.UTF8Encoding $true
        [System.IO.File]::WriteAllLines($sFullPath, $sResult, $UTF8WithBomEncoding)    
        # ---------- Save server and port in domain file ----------
        $hResult = @{Apps = @{}}
        foreach ($sApp in $Global:Config.Apps.Keys) {
            if ($Global:Config.Apps.$sApp.Server) {
                $hResult.Apps.$sApp = @{
                    Server = $Global:Config.Apps.$sApp.Server
                }
                if ($Global:Config.Apps.$sApp.Port) {
                    $hResult.Apps.$sApp.Port = $Global:Config.Apps.$sApp.Port
                }
            }
        }
        # Only the Apps section is replaced: the other sections (Modules, ...) are kept.
        Update-DomainConfigFile -Section Apps -Value $hResult.Apps
    }
    Exit
}

function Invoke-ScriptPause {
    Invoke-Pause -MessageColor Blue -ReplaceByLine
}

function Invoke-RemoteC {
    Param(
        [Parameter(Mandatory, Position = 0)]
        [object]$Computer
    )
    if ($Computer.name) {
        &explorer "\\$($Computer.name)\C$"
    } else {
        &explorer "\\$($Computer)\C$"
    }
}

function Edit-McAfee_ModuleConfiguration {

}

function Get-McAfee_ModuleConfigurationStructure {
    return @{
        Connection = @{
            Server = "string"
            Port = "int"
            Username = "string"
            Password = "securestring"
        }
        App = @{

        }
        Domain = @{
            Tags = "string"
            Filter = "string"
        }
        User = @{

        }
    }
}

function Set-ModuleConfiguration {
    Param(
        [Parameter(Mandatory, Position = 0)]
        [string]$ModuleName
    )

}

function Show-FindCustomObject_GUI {
    $fFindMenus = Get-Function "Find-*_SearchMenuObject"
    $aDialogRows = @(
        New-CLIDialogSeparator -Text "Find a custom object" -AutoLength
    )
    foreach ($f in $fFindMenus) {
        $o = . $f
        $sbMenu = [scriptblock]::Create("Invoke-FindCustomObject ""$($o.Type)""")
        $aDialogRows += New-CLIDialogButton -Text ($o.Name + " ($($o.Category))") -Object $sbMenu -Keyboard $o.Keyboard -Underline $o.Underline -AddNewLine
    }
    $aDialogRows += New-CLIDialogSeparator -AutoLength
    $aDialogRows += Get-GoTo_ProjectMenu
    $aDialogRows += New-CLIDialogSeparator -AutoLength
    $oDialog = New-CLIDialog -Rows $aDialogRows
    while ($true) {
        $oDialogResult = Invoke-CLIDialog $oDialog -Execute
        switch -Wildcard ($oDialogResult.PSTypeNames[0]) {
            "DialogResult.Action.Exit" {
                return $oDialogResult
            }
            "DialogResult.Action.Back" {
                if ($oDialogResult.Depth -eq 0) {
                    $oDialogResult.Depth += 1
                    return $oDialogResult
                }
            }
        }
    }
}


# Register the project footer menu used as the default by the object dialog
# engine (PSSomeCLIThings). This is the only project-specific wiring the engine
# needs; everything else is resolved by naming convention.
# ($Global:Config / $Global:ConnectionInfo are initialised in the Includes region.)
Set-CLIDialogDefaultMenu { Get-GoTo_ProjectMenu }

function Show-AdvancedMenu {
    $oDialog = New-CLIDialog -Rows @(
        New-CLIDialogSeparator -AutoLength -Text "Advanced Menu" -ForegroundColor Blue
        New-CLIDialogButton -Text "Manage Connection Info" -Underline 0 -Keyboard M -Object { Invoke-ConnectionInfoManager } -AddNewLine
        New-CLIDialogButton -Text "Enable/disable modules" -Underline 16 -Keyboard O -Object { Invoke-ProjectModuleManager } -AddNewLine
        New-CLIDialogButton -Text "Find custom object" -Underline 0 -Keyboard F -Object { Show-FindCustomObject_GUI } -AddNewLine
        New-CLIDialogSeparator -AutoLength -ForegroundColor Blue
        Get-GoTo_ProjectMenu -HideAdvanced
    )
    while ($true) {
        $oDialogResult = Invoke-CLIDialog $oDialog -Execute
        switch -Wildcard ($oDialogResult.PSTypeNames[0]) {
            "DialogResult.Action.Exit" {
                return $oDialogResult
            }
            "DialogResult.Action.Back" {
                if ($oDialogResult.Depth -eq 0) {
                    $oDialogResult.Depth += 1
                    return $oDialogResult
                }
            }
        }
    }
}

$Host.UI.RawUI.WindowTitle = 'Hotline_tool'

Invoke-Search -BackForbidden
