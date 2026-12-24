# PSSomeHPEIMCThings

PowerShell module wrapping the HPE IMC (Intelligent Management Center) REST API for device management, VLAN operations, fault monitoring, topology, and network asset queries.

## Author
**Loïc Ade**

## Version
1.0.0

## Description
PSSomeHPEIMCThings provides a comprehensive PowerShell interface to the HPE IMC REST API. It covers connection management, device inventory, VLAN operations, fault monitoring, network topology, asset tracking, and device location lookups. All API functions use a shared connection object that handles authentication and HTTP calls.

## Installation

```powershell
Import-Module PSSomeHPEIMCThings
```

## Requirements
- PowerShell 5.1 or higher
- Network access to an HPE IMC server

## Connection

All API functions require an `$HPEIMCAPI` connection object. If not passed explicitly, they default to `$Global:HPEIMCAPI`.

```powershell
# Connect via API (stores connection globally)
Connect-HPEIMCAPI -Address "imc.example.com" -Port 8443 -Credential (Get-Credential) -GlobalVar

# Or connect via GUI
Connect-HPEIMC_GUI
```

## Functions

### Connection Functions (3)

| Function | Description |
|----------|-------------|
| `Connect-HPEIMCAPI` | Establishes connection to HPE IMC API with credentials |
| `Connect-HPEIMC_GUI` | GUI-based connection helper with dialog |
| `Get-HPEIMC_RequiredConnectionInfo` | Returns required connection parameters |

### Device Functions (6)

| Function | Description |
|----------|-------------|
| `Get-IMCResourceDevice` | Retrieves devices with filtering and property expansion (vendor, model, asset, interface) |
| `Get-IMCDeviceAdditionalInfo` | Retrieves additional device attributes |
| `Get-IMCDeviceInterface` | Retrieves device interfaces/ports |
| `Get-IMCDeviceViews` | Retrieves custom and IP views for a device |
| `Search-IMCDevice` | Searches for devices by IP, MAC, ID, or label |
| `Invoke-SynchronizeDevice` | Triggers device synchronization |

### Resource Functions (4)

| Function | Description |
|----------|-------------|
| `Get-IMCResourceDeviceCategory` | Retrieves device categories |
| `Get-IMCResourceSeries` | Retrieves device series with vendor filtering |
| `Get-IMCResourceModel` | Retrieves device models by name, vendor, series, etc. |
| `Get-IMCResourceVendor` | Retrieves vendor information |

### View Functions (2)

| Function | Description |
|----------|-------------|
| `Get-IMCCustomView` | Retrieves custom view information |
| `Get-IMCIPView` | Retrieves IP view information |

### Topology & Link Functions (3)

| Function | Description |
|----------|-------------|
| `Get-IMCTopoNodeAndLink` | Retrieves topology nodes and links |
| `Get-IMCDeviceLink` | Retrieves device links for a specific topology |
| `Get-IMCAllDeviceLinks` | Retrieves all device links across all custom views |

### Fault Functions (2)

| Function | Description |
|----------|-------------|
| `Get-IMCFaultBoard` | Retrieves fault board information |
| `Get-IMCFaultRealTime` | Retrieves real-time fault/alarm information |

### Network Asset Functions (1)

| Function | Description |
|----------|-------------|
| `Get-IMCNetAsset` | Retrieves network asset information with filtering |

### Network Access Functions (2)

| Function | Description |
|----------|-------------|
| `Search-NetworkDeviceInIMC` | Searches for network devices by MAC, IP, or DNS name |
| `Get-NetworkDeviceInIMCInfo` | Comprehensive device location lookup (device, port, switch, VLAN) |

### VLAN Functions (4)

| Function | Description |
|----------|-------------|
| `Get-IMCDeviceVlan` | Retrieves VLAN information for a device |
| `Update-IMCDeviceVlan` | Updates VLAN information on a device |
| `Get-IMCDevicePhysicsPort` | Retrieves physical port information |
| `Get-IMCDevicePortVlan` | Retrieves port VLAN associations |

## Usage Examples

### Connecting to IMC

```powershell
# API connection with credentials
$cred = Get-Credential
Connect-HPEIMCAPI -Address "imc.example.com" -Port 8443 `
                  -Credential $cred -ignoreSSLError -GlobalVar

# GUI connection
Connect-HPEIMC_GUI
```

### Device Inventory

```powershell
# Get all devices
$devices = Get-IMCResourceDevice

# Search a specific device by IP
$device = Search-IMCDevice -Device "10.0.1.50"

# Get device with expanded properties (vendor, model, asset info)
$device = Get-IMCResourceDevice -ip "10.0.1.50" -ExpandProperty "vendor", "model", "asset"

# Get device interfaces
$interfaces = Get-IMCDeviceInterface -id 42

# Get additional device attributes
$info = Get-IMCDeviceAdditionalInfo -id 42 -AsHashtable
```

### Device Location Lookup

```powershell
# Find where a device is connected (switch, port, VLAN)
$location = Get-NetworkDeviceInIMCInfo -Device "10.0.1.100"

# Search by MAC address
$result = Search-NetworkDeviceInIMC -Device "AA:BB:CC:DD:EE:FF"

# Search by DNS name
$result = Search-NetworkDeviceInIMC -Device "workstation01.domain.local"
```

### VLAN Management

```powershell
# Get VLANs on a device
$vlans = Get-IMCDeviceVlan -devIP "10.0.1.1"

# Get port VLAN associations
$portVlans = Get-IMCDevicePortVlan -devId "42" -ifIndex "1"

# Update VLAN
Update-IMCDeviceVlan -devId "42" -vlanId 100 -vlanName "Users" -vlanStatus 1

# Get physical ports
$ports = Get-IMCDevicePhysicsPort -deviceId "42"
```

### Fault Monitoring

```powershell
# Get real-time faults
$faults = Get-IMCFaultRealTime

# Get fault board
$board = Get-IMCFaultBoard
```

### Topology & Views

```powershell
# Get custom views
$views = Get-IMCCustomView

# Get topology nodes and links for a view
$topo = Get-IMCTopoNodeAndLink -topoId 1

# Get all device links across views
$allLinks = Get-IMCAllDeviceLinks

# Get device views
$deviceViews = Get-IMCDeviceViews -id 42 -CustomView -IPView
```

### Resource Queries

```powershell
# List vendors
$vendors = Get-IMCResourceVendor

# List device series for a vendor
$series = Get-IMCResourceSeries -vendorName "HP"

# List models
$models = Get-IMCResourceModel -vendor 25 -series 10

# List categories
$categories = Get-IMCResourceDeviceCategory

# Network assets
$assets = Get-IMCNetAsset -assetName "switch*"
```

### Pagination

Most list functions support pagination:

```powershell
# Get first 50 devices
$devices = Get-IMCResourceDevice -start 0 -size 50

# Get total count only
$total = Get-IMCResourceDevice -total $true

# Sorted results
$devices = Get-IMCResourceDevice -orderBy "ip" -desc $true
```

## Common Workflows

### Network Device Audit

```powershell
Connect-HPEIMCAPI -Address "imc.example.com" -Port 8443 `
                  -Credential $cred -ignoreSSLError -GlobalVar

# Get all devices with full details
$devices = Get-IMCResourceDevice -ExpandProperty "vendor", "model", "asset"

# Export to CSV
$devices | Select-Object label, ip, sysName, vendorName, modelName, location |
    Export-Csv -Path "device-inventory.csv" -NoTypeInformation
```

### Find Device Location

```powershell
# Where is this IP connected?
$location = Get-NetworkDeviceInIMCInfo -Device "10.0.5.42"

if ($location) {
    Write-Host "Device: $($location.DeviceName)"
    Write-Host "Connected to: $($location.SwitchName) port $($location.PortName)"
    Write-Host "VLAN: $($location.VlanId) ($($location.VlanName))"
}
```

### VLAN Inventory per Switch

```powershell
# Get all switches
$switches = Get-IMCResourceDevice -category 0

foreach ($switch in $switches) {
    $vlans = Get-IMCDeviceVlan -devId $switch.id
    Write-Host "$($switch.label): $($vlans.Count) VLANs"
}
```

## Architecture

All API functions follow the same pattern:
- Accept an optional `$HPEIMCAPI` connection object (defaults to `$Global:HPEIMCAPI`)
- Build query parameters from function parameters
- Call the IMC REST API via `$HPEIMCAPI.CallAPIGet()` or `$HPEIMCAPI.CallAPI()`
- Return parsed API response objects

## API Coverage

| IMC API Area | Coverage |
|-------------|----------|
| Platform Resources (plat/res) | Devices, Models, Series, Vendors, Categories, Views, Links, Topology |
| Fault Management | Real-time faults, Fault board |
| VLAN Management | VLAN queries, VLAN updates, Port VLANs, Physical ports |
| Network Assets | Asset queries with filtering |
| Network Access | Device search (MAC/IP/DNS), Device location lookup |

## License

This module is licensed under the **PolyForm Noncommercial License 1.0.0**.

See the [LICENSE](LICENSE) file for full license text.

**Required Notice**: Copyright Loïc Ade (https://github.com/qqt-lo4)

## Support

For issues, questions, or contributions, please contact the author.

## Version History

- **1.0.0** (Initial Release)
  - Connection management (API and GUI)
  - Device inventory with property expansion
  - Resource queries (vendors, models, series, categories)
  - Custom and IP view management
  - Topology and link retrieval
  - Fault monitoring (real-time and board)
  - VLAN management (query and update)
  - Network asset queries
  - Device location lookup (switch, port, VLAN)
