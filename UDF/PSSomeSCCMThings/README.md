# PSSomeSCCMThings

PowerShell module providing utilities for interacting with the SCCM (ConfigMgr) AdminService API: authentication, computer and network adapter queries, and primary device/user relationship management.

## Requirements

- PowerShell 5.1 or later
- Windows operating system
- Optional: PSSomeCoreThings module (for `Read-ServerPortCred`, `Invoke-IgnoreSSL`)
- An SCCM (ConfigMgr) server with AdminService API enabled

## Installation

Import the module from the `UDF` directory:

```powershell
Import-Module "G:\Scripts\PowerShell\UDF\PSSomeSCCMThings"
```

## Functions

### Connect (1)

| Function | Description |
|---|---|
| `Connect-SCCMAPI` | Authenticates to an SCCM AdminService endpoint and returns a session object with CallAPI() method |

### Other (3)

| Function | Description |
|---|---|
| `Get-SCCMComputer` | Retrieves a computer resource from SCCM by name |
| `Get-SCCMResourceNetworkAdapter` | Retrieves network adapters (with MAC address) for an SCCM resource |
| `Read-SCCMInfo` | Interactively prompts for SCCM server address, port, and credentials |

### PrimaryDeviceUser (3)

| Function | Description |
|---|---|
| `Get-PrimaryDevice` | Retrieves the primary device(s) assigned to a user |
| `Get-PrimaryUser` | Retrieves the primary user(s) assigned to a machine |
| `Get-UserMachineRelationship` | Queries user-machine relationship entries with decoded source types |

## Usage

```powershell
# Connect to SCCM AdminService
$sccm = Connect-SCCMAPI -Server "sccm.contoso.com" -Port 443 -Credential (Get-Credential)

# Or store as global variable
Connect-SCCMAPI -Server "sccm.contoso.com" -Port 443 -Credential (Get-Credential) -GlobalVar

# Query a computer
Get-SCCMComputer -Name "PC-001"

# Get network adapters for a resource
Get-SCCMResourceNetworkAdapter -ResourceId "16777220"

# Find primary device for a user
Get-PrimaryDevice -DomainUser "CONTOSO\jdoe"

# Find primary user for a machine
Get-PrimaryUser -Machine "PC-001"
```

## License

This project is licensed under the [PolyForm Noncommercial License 1.0.0](LICENSE).

## Author

Loïc Ade
