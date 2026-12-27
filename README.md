# Hotline_tool

Hotline_tool (version 3.0, first public release) is a PowerShell console that gives hotline teams a single entry point to Active Directory objects: users, computers and groups.

From a displayed object, the operator jumps to the connected tools: SCCM, Trellix ePO On-Prem, Check Point EPM On-Prem, LAPS, HPE IMC, plus network and remote administration tools.

This guide covers installing, configuring and maintaining the tool, then writing your own modules. Daily use is covered only as far as support needs it.

- [Requirements](#requirements)
- [Folder layout and installation](#folder-layout-and-installation)
- [Starting the tool](#starting-the-tool)
- [Configuration](#configuration)
- [Modules](#modules)
- [Connection info](#connection-info)
- [Daily use](#daily-use)
- [Troubleshooting](#troubleshooting)
- [Developing a module](#developing-a-module)

## Requirements

The workstation must be domain-joined and run Windows PowerShell 5.1 or later; PowerShell 7 is supported too. Active Directory queries go through LDAP (ADSI), so the RSAT ActiveDirectory module is not needed.

External tools are optional. Without one, only the matching button fails.

| Tool | Used by | Where the tool looks for it |
| --- | --- | --- |
| PAExec | Remote admin → PAExec | `PATH`, then the `tools\paexec\` folder of the script |
| PuTTY | Remote admin → Putty | `PATH`, then `Program Files\PuTTY\putty.exe` (64- or 32-bit) |
| Nmap | nmap menus | Nmap uninstall key in the registry |
| SCCM console (CmRcViewer) | SCCM → Run SCCM Remote Control | `C:\Program Files (x86)\Configuration Manager\Console\bin\i386\CmRcViewer.exe` |
| Remote Desktop client (mstsc) | Remote admin → Remote Desktop | Built into Windows |

Required rights depend on the action:

- **AD read**: the operator's own session account is enough.
- **AD write** (enable/disable, unlock, password reset, group members, manager, expiration, primary computers): a delegated account, asked for on the first such action (application `ADRW`).
- **LAPS, SCCM, Trellix ePO, Check Point EPM, HPE IMC**: an account allowed on each tool, asked for on first use.

## Folder layout and installation

Installing the tool means copying its whole folder to the workstation or to a share. Nothing is installed in the PowerShell profile: everything loads from the script folder.

```
Hotline_tool\
├── Hotline_tool.ps1        Main script
├── UDF\                    Shared libraries (PSSome*Things), always loaded
├── Project_Modules\        Feature modules, can be switched on/off from the Advanced menu
│   ├── Base\               UI core, always loaded
│   ├── AD, ADPrimaryUser, SCCMPrimaryUser, SCCMRemoteControl, LAPS, TrellixOnPrem, McAfee, CheckPointEPSOnPrem, IMC,
│   └── Network, DNS, Nmap, Programs, RemoteConnection, Sessions, Aruba_Instant, Wifi_Finder
├── Custom_Modules\         Customer-specific modules (not in the repository)
├── input\                  JSON configuration files
└── tools\paexec\           PAExec, when it is not in PATH
```

Operators need write access to the `input` folder: the tool saves servers, ports, user names and module states there.

When a `.devfolder` file sits at the root, the tool reads its files from `input\Hotline_tool\` instead of `input\`. This mode is for the development workstation only.

## Starting the tool

The recommended way opens a dedicated console, which closes when the tool exits:

```powershell
powershell.exe -ExecutionPolicy Bypass -File "<folder>\Hotline_tool.ps1"
```

The script takes one optional parameter:

| Parameter | Purpose |
| --- | --- |
| `-CustomModules <path>` | Folder of customer modules to load instead of `Custom_Modules\`. A path that does not exist raises a warning, and the default folder is used. |

Loading the libraries and modules takes a few seconds, with a progress bar. The search screen then appears.

- **Accepted input**: name or identity of an AD object (user, computer, group), IP address, MAC address, DNS name.
- **Exit**: the **Exit** button saves the servers, ports and user names entered during the session, then closes the console.

Dot-sourcing the script (`. .\Hotline_tool.ps1`) in an existing console works, but **Exit** then closes that console. Running it again in the same session starts from clean menus: modules disabled in the meantime are unloaded.

## Configuration

Configuration lives in three JSON files in the `input\` folder, all optional. They are merged at startup; on a conflict, the domain file wins over the user file, which wins over the application file.

| File | Scope | Precedence | Written by the tool |
| --- | --- | --- | --- |
| `domain_<DOMAIN>.json` (e.g. `domain_CONTOSO.LOCAL.json`) | Every operator of the domain | 1 (highest) | Yes: servers and ports on exit, module state on every toggle |
| `user_<DOMAIN>_<LOGIN>.json` | One operator | 2 | Yes: user names on exit (whole file rewritten) |
| `config.json` | The installation | 3 | No |

`<DOMAIN>` is the workstation's `USERDNSDOMAIN` variable and `<LOGIN>` its `USERNAME` variable.

Recognized entries:

| Entry | Content |
| --- | --- |
| `Apps.<Application>` | `Server`, `Port`, `Username`: default values offered in the connection dialog |
| `Modules.<Module>` | `true` or `false`: whether the module is loaded. A module missing from the section is loaded. |
| `CustomModulesPaths` | A folder, or an array of folders, holding extra modules to load after `Custom_Modules\`. Environment variables are expanded (`%APPDATA%\...`); relative paths start from the script folder. A folder that does not exist raises a warning at startup. |
| `RequiredConnectionInfo.<Application>` | Legacy format: fields to ask for an application whose module declares none |

Sample domain file:

```json
{
  "Apps": {
    "McAfee": { "Server": "srv-epo", "Port": "8443" }
  },
  "Modules": {
    "SCCMPrimaryUser": false,
    "CheckPointEPSOnPrem": false
  },
  "CustomModulesPaths": [
    "\\\\fileserver\\hotline\\modules",
    "%APPDATA%\\Hotline_tool\\Modules"
  ]
}
```

No password is ever written to disk: passwords stay in memory for the session. Files are written as UTF-8 with BOM so that PowerShell 5.1 reads them correctly.

## Modules

Each folder of `Project_Modules\` is a module that adds menu rows and properties to the object screens. Every module is loaded unless the configuration disables it; `Base` is always loaded.

| Module | Adds |
| --- | --- |
| AD | User, computer and group views; Edit (enable/disable, unlock, password, expiration, manager, group members); locked-out events |
| ADPrimaryUser | Primary users (computer) and primary devices (user) stored in AD (`msDS-PrimaryComputer`): display, add, remove. Requires AD. |
| SCCMPrimaryUser | Primary user (computer) and primary devices (user) read from the SCCM API |
| SCCMRemoteControl | Run SCCM Remote Control (needs only the SCCM console, not the API) |
| LAPS | Show LAPS password, password history, change of expiration |
| TrellixOnPrem | Find Endpoint in → Trellix ePO On-Prem; ePO system info, protection status, policies, custom properties, client tasks, open in browser; Find custom object. Requires McAfee. |
| McAfee | Agent actions used by TrellixOnPrem (force agent communication, custom property) |
| CheckPointEPSOnPrem | Find Endpoint in → Check Point EPM On-Prem; endpoint info and policies |
| IMC | Find Endpoint in → IMC; device location by IP or MAC; VLAN change |
| Network | Ping, IP view, subnet and mask tools, whois |
| DNS | DNS query, whois, go to IP |
| Nmap | Quick, intense and other nmap scans on hosts, ranges and networks |
| Programs | Windows tools → Installed programs |
| Sessions | Windows tools → Opened sessions; session log off, including a locked-out user's session |
| RemoteConnection | Remote admin → Remote Desktop, Putty, PAExec, PowerShell |
| Aruba_Instant, Wifi_Finder | No menu entry in this version |

### Enabling and disabling a module

1. Open **Advanced menu → Enable/disable modules** (key **O**).
2. Select a module: `[x]` (green) means loaded, `[ ]` (grey) means unloaded.
3. The change applies on the next object displayed; no restart is needed.

The choice is saved in the `Modules` section of the domain file, so it applies to every operator of the domain. To set a module's state by hand, edit that section and restart the tool.

Some modules require another one, for instance `ADPrimaryUser` requires `AD`:

- A module whose required module is disabled is not loaded, whatever its own state. The module screen shows it as `[ ] ADPrimaryUser (requires AD)`, and selecting it is refused.
- Disabling `AD` also unloads `ADPrimaryUser`. Only `AD` is saved as disabled.
- Enabling `AD` again also reloads `ADPrimaryUser`, as long as it is still enabled in the configuration.

`TrellixOnPrem` requires `McAfee`, which provides its agent actions (force agent communication, custom property): disabling `McAfee` also unloads `TrellixOnPrem`.

### Customer modules

Modules in `Custom_Modules\` (or the folder given with `-CustomModules`), then in the folders of `CustomModulesPaths`, load after the project modules. They can replace a project button or property by registering the same name; disabling them brings the original back. They are not listed in the module screen: enable or disable them through the `Modules` section of the configuration, then restart.

The content of `Custom_Modules\` is ignored by git (see `.gitignore`): customer modules are versioned and shipped on their own.

## Connection info

The tool asks for connection info the first time an action needs an application, then reuses it for the rest of the session. Server, port and user name are pre-filled from the `Apps` section of the configuration.

| Application name | Used for | Asks for |
| --- | --- | --- |
| `ADRW` | Every AD write action | Credential |
| `LAPS` | LAPS password and expiration | Credential |
| `SCCM` | Primary user and primary devices | Server, port, credential |
| `McAfee` | Every Trellix ePO On-Prem action | Server, port, credential |
| `CP_EPM_OnPrem` | Check Point EPM On-Prem | Server, port, credential |
| `HPEIMC` | HPE IMC device location and VLAN change | Server, port, credential |

The application name is the key to use under `Apps` in the configuration files, for instance `Apps.SCCM.Server`.

Each application declares the fields it needs in a `Get-<Application>_RequiredConnectionInfo` function (see [Connecting to an external application](#connecting-to-an-external-application)). An application with no such function and no `RequiredConnectionInfo` entry in the configuration fails with "`<Application>` is an unknown app for this script".

A wrong password stays in memory until the session ends. To fix it without restarting, open **Advanced menu → Manage Connection Info** and edit the application's entry.

## Daily use

The operator types an object at the search prompt and lands on that object's screen. Every screen is driven from the keyboard: arrow keys move between buttons, Enter runs one, and an underlined letter is a shortcut.

An object screen has three parts:

1. **Header and properties**: the object's name and type, then its main attributes (for a computer: LDAP path, principal name, IP addresses, description, OS, creation date).
2. **Action rows**: one row per topic, each filled by the loaded modules (Display, Edit, AD primary users, LAPS, Windows tools, Remote admin, SCCM, Find Endpoint in…).
3. **Footer**: **Refresh** reloads the object; **Go to** offers Back, Search for another object, Advanced menu and Exit.

The **Advanced menu** holds the maintenance screens:

| Entry | Purpose |
| --- | --- |
| Manage Connection Info | Edit the connection info entered during the session |
| Enable/disable modules | Load or unload a project module (see [Modules](#modules)) |
| Find custom object | Search objects outside AD, such as a Trellix ePO system |

## Troubleshooting

| Symptom | Cause | Fix |
| --- | --- | --- |
| `<Application> is an unknown app for this script` | The application declares no required connection info | Add a `Get-<Application>_RequiredConnectionInfo` function to its module, or a `RequiredConnectionInfo.<Application>` entry to the configuration |
| `Failed to load <file>` at startup | A module file raised an error while loading | Fix the named file; the rest of the module still loads |
| `CustomModulesPaths: folder not found` warning | A folder of `CustomModulesPaths` does not exist or is not reachable | Fix the path in the configuration, or check access to the share |
| `Running scripts is disabled on this system` | Execution policy | Start with `-ExecutionPolicy Bypass` (see [Starting the tool](#starting-the-tool)) |
| `Authentication canceled` | The connection dialog was cancelled | Run the action again |
| An action keeps failing after a wrong password | The wrong password is kept for the session | Advanced menu → Manage Connection Info |
| PAExec, Putty, nmap or SCCM Remote Control does not start | Tool not found | Install it, or put PAExec in `tools\paexec\` (see [Requirements](#requirements)) |
| Buttons of a disabled module still show | Version without the startup clean-up, run again in the same console | Close the console and start the tool again |
| `Module <name> : <message>` in red in the module screen | The domain file is not valid JSON, or not writable | Fix the JSON or the folder rights; the tool never overwrites a file it cannot read |
| Servers or user names are not remembered | The console was closed without **Exit**, no connection info was entered, or `input` is read-only | Leave with **Exit**; check write access to `input` |

## Developing a module

A module adds buttons and properties to the object screens, and the functions behind them. Nothing in the tool needs to change: the module declares what it adds, and the display engine (`PSSomeCLIThings`) finds its functions by their names.

### Where to put it

| Folder | For |
| --- | --- |
| `Custom_Modules\<Name>\` | A module for your own environment, kept out of the tool's repository |
| A folder listed in `CustomModulesPaths` | Modules shared by a team from a file share or a separate repository |
| `Project_Modules\<Name>\` | A module shipped with the tool for every user |

The folder name is the module name. It is also the key of the `Modules` section that enables or disables it, so it must not match another module's name.

### Files of a module

```
MyModule\
├── MyModule.psd1     Manifest
├── MyModule.psm1     Loader: dot-sources every .ps1 of the folder
├── _Menu.ps1         Buttons (Register-CLIMenuButton)
├── _Properties.ps1   Properties (Register-CLIObjectProperty), optional
├── _Types.ps1        Type aliases (Register-CLIMenuTypeAlias), optional
└── *.ps1             One function per file
```

The manifest and the loader are the same for every module; copy them and change the name and the GUID (`New-Guid`):

```powershell
# MyModule.psd1
@{
    RootModule        = 'MyModule.psm1'
    ModuleVersion     = '1.0.0'
    GUID              = '<new GUID>'
    Author            = '<you>'
    Description       = 'Hotline_tool module: MyModule.'
    PowerShellVersion = '5.1'
    FunctionsToExport = '*'
    CmdletsToExport   = @()
    VariablesToExport = @()
    AliasesToExport   = '*'
}
```

```powershell
# MyModule.psm1
foreach ($Script in (Get-ChildItem -Path $PSScriptRoot -Filter '*.ps1' -File -Recurse)) {
    try {
        . $Script.FullName
    } catch {
        Write-Error "Failed to load $($Script.FullName): $_"
    }
}
```

### Adding a button

`_Menu.ps1` runs when the module loads. Each `Register-CLIMenuButton` call adds one button to a row of an object screen:

```powershell
Register-CLIMenuButton -Type "ADUser" -Function @("", "LogonInfo", "AllInfo") -MenuRow "My company" `
    -Name "ADUser.MyCompany.Badge" -Text "Show &badge" `
    -Object { Show-CLIDialogObject $args[0] "Badge" }
```

| Parameter | Meaning |
| --- | --- |
| `-Type` | Object type the button applies to: `ADUser`, `ADComputer`, `ADGroup`, `ADObject`, `Computer`, `IPAddress`, `Network`…, or `*` for every object |
| `-MenuRow` | Row header. Buttons of several modules can share a row (e.g. `Find Endpoint in`). |
| `-Name` | Stable, unique identifier, by convention `<Type>.<Row>.<Action>`. Registering an existing name replaces that button. |
| `-Text` | Label; the letter after `&` is the keyboard shortcut |
| `-Object` | Scriptblock run on selection; `$args[0]` is the displayed object |
| `-Function` | Views showing the button: `""` = base view, `"<View>"`, or `"*"` (default) = all views |
| `-Filter` | Optional scriptblock; the button shows only when it returns true for `$args[0]` |
| `-Order` | Position within a shared row (default 100) |

### Adding a property

`_Properties.ps1` adds lines to the property block of an object screen. The expression receives the object as `$_`:

```powershell
Register-CLIObjectProperty -Type "ADUser" -Name "ADUser.EmployeeId" -Header "Employee ID" `
    -Expression { $_.employeeID } -After "ADUser.Department"

# Hide a property another module shows
Register-CLIObjectProperty -Type "ADUser" -Name "ADUser.Company" -Hide
```

`-Function` scopes the property to a view, `-After` / `-Before` place it next to another property by name, and `-HideIfEmpty` drops it when the value is empty. A view that shows only a table registers an `-Empty` marker, so it does not repeat the base properties:

```powershell
Register-CLIObjectProperty -Type "ADUser" -Function "Badge" -Name "ADUser.Badge.None" -Empty
```

`_Types.ps1` declares that a type also counts as a more generic one, so buttons registered on the generic type show on it too:

```powershell
Register-CLIMenuTypeAlias -Type "ADComputer" -IsAlso "Computer"
```

### Adding a view

`Show-CLIDialogObject $object "Badge"` opens the `Badge` view of the object. The engine looks for functions named after the object type and the view name, spaces removed:

| Function | Role |
| --- | --- |
| `Get-<Type>-<View>_ObjectContent` | Returns the table to display (required for a table view) |
| `Invoke-<Type>-<View>_FunctionOnObject` | Runs when the operator selects a row of the table |
| `Connect-<Type>To<View>` | Runs before the view: connects to an external application, or returns a cancel result |
| `Convert-<Type>To<View>` | Turns the object into another one before display (e.g. an AD computer into its ePO system) |
| `Get-<Type>_ObjectName` | Header name of a new object type |

The content function returns a hashtable describing the table:

```powershell
function Get-ADUser-Badge_ObjectContent {
    Param(
        [Parameter(Mandatory, Position = 0)]
        [object]$User
    )
    $aBadges = Get-MyCompanyBadge -SamAccountName $User.samaccountname
    return @{
        PropertyName         = "Badge"
        FriendlyPropertyName = "Badges"
        Properties           = @(
            @{ l = "Number"; e = { $_.Number } }
            @{ l = "Valid until"; e = { $_.ValidUntil } }
        )
        Value                = $aBadges
        EmptyMessage         = "User has no badge"
    }
}
```

`Project_Modules\SCCMPrimaryUser` is a small complete example: buttons on two types, two table views with `-Empty` markers, a connection step and its `Get-SCCM_RequiredConnectionInfo`.

### Connecting to an external application

An application that needs a server or an account declares the fields to ask for, then reads them with `Get-ConnectionInfo`:

```powershell
function Get-MyCompanyAPI_RequiredConnectionInfo {
    return @{
        Server     = $true
        Port       = $true
        Credential = $true
    }
}

function Connect-ADUserToBadge {
    $hInfo = Get-ConnectionInfo -Name "MyCompanyAPI"
    if ($hInfo) {
        Connect-MyCompanyAPI @hInfo
        return New-DialogResultAction "Validate" -Value $hInfo
    }
    return New-DialogResultAction "Cancel"
}
```

The tool asks once per session, pre-fills `Apps.MyCompanyAPI` from the configuration and saves the server, port and user name on exit.

To change AD objects, reuse the `ADRW` connection of the `AD` module (`Get-ConnectionInfo -Name "ADRW"`) and declare `AD` as required.

### Requiring another module

A module that needs another Hotline_tool module, to call its functions or reuse its connection, declares it in its manifest:

```powershell
# MyModule.psd1
@{
    # ... RootModule, GUID, etc.
    PrivateData = @{
        HotlineTool = @{
            RequiredProjectModules = @('AD')
        }
    }
}
```

The tool then loads the required modules first, does not load the module when one of them is disabled, and unloads it when one of them is disabled at runtime (see [Enabling and disabling a module](#enabling-and-disabling-a-module)). A required module that does not exist, or a circular requirement, raises a warning at startup. PowerShell's own `RequiredModules` key is not used: it would look for the module in `PSModulePath`, not in the tool's folders.

### Rules

- **Reusable code goes in a library.** Put API calls and data logic in a UDF library or your own PowerShell module; keep the Hotline_tool module to menus, properties, views and `_GUI` functions.
- **Declare the modules you call.** A module may call a function of another Hotline_tool module only if it declares that module as required (see [Requiring another module](#requiring-another-module)); otherwise the call fails when that module is disabled.
- **Unique names.** Function names, button names and property names must not clash with another loaded module, unless you mean to replace an entry.
- **PowerShell 5.1.** Test with `powershell.exe`, not only `pwsh`, and avoid .NET Core-only APIs.
- **Registration only in `_Menu.ps1`, `_Properties.ps1` and `_Types.ps1`.** The tool records which module registered each entry, so it can remove them when the module is disabled.

### Testing

1. Put the folder in `Custom_Modules\` or in a folder of `CustomModulesPaths`, then start the tool.
2. Display an object of the type you registered on and check the new row.
3. List what the module registered from the tool's console: `Get-CLIMenuButton -Type ADUser | ForEach-Object { $_ } | Where-Object { $_.Module -eq 'MyModule' }`.
4. Disable it with `"Modules": { "MyModule": false }` and restart: its buttons and properties disappear, and any entry it replaced comes back.
