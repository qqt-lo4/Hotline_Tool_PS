# ---------------------------------------------------------------------------
# Property registrations for the TrellixOnPrem module's object views.
# Runs at module load (dot-sourced by TrellixOnPrem.psm1), like _Menu.ps1.
#
# Only the STATIC property views are registered here. The two OS/product
# conditional views (Get-EPOSystem-EPOSystem_ObjectProperties and
# Get-EPOSystem-ProtectionStatus_ObjectProperties) and the null
# Get-IP-TrellixOnPrem_ObjectProperties remain legacy functions: the engine
# falls back to them (Get-CLIObjectPropertyList) so their imperative
# OS-version/OS-type/product branching keeps working unchanged.
# ---------------------------------------------------------------------------

# --- EPOSystem, "Custom properties" view (client-customisable: the meaning of
#     "Custom property 1..8" depends on the customer's ePO configuration) ---
Register-CLIObjectProperty -Type "EPOSystem" -Function "CustomProperties" `
    -Name "EPOSystem.CustomProperties.SystemName" -Header "System Name" `
    -Expression { $_."EPOLeafNode.NodeName" }
Register-CLIObjectProperty -Type "EPOSystem" -Function "CustomProperties" `
    -Name "EPOSystem.CustomProperties.SystemTreeLocation" -Header "System Tree location" `
    -Expression { $_."EPOBranchNode.NodeTextPath2" }
Register-CLIObjectProperty -Type "EPOSystem" -Function "CustomProperties" `
    -Name "EPOSystem.CustomProperties.LastCommunication" -Header "Last Communication" `
    -Expression { [datetime]($_."EPOLeafNode.LastUpdate") }
Register-CLIObjectProperty -Type "EPOSystem" -Function "CustomProperties" `
    -Name "EPOSystem.CustomProperties.Tags" -Header "Tags" `
    -Expression { $_."EPOLeafNode.Tags" }
Register-CLIObjectProperty -Type "EPOSystem" -Function "CustomProperties" `
    -Name "EPOSystem.CustomProperties.CustomProperty1" -Header "Custom property 1" `
    -Expression { $_."EPOComputerProperties.UserProperty1" }
Register-CLIObjectProperty -Type "EPOSystem" -Function "CustomProperties" `
    -Name "EPOSystem.CustomProperties.CustomProperty2" -Header "Custom property 2" `
    -Expression { $_."EPOComputerProperties.UserProperty2" }
Register-CLIObjectProperty -Type "EPOSystem" -Function "CustomProperties" `
    -Name "EPOSystem.CustomProperties.CustomProperty3" -Header "Custom property 3" `
    -Expression { $_."EPOComputerProperties.UserProperty3" }
Register-CLIObjectProperty -Type "EPOSystem" -Function "CustomProperties" `
    -Name "EPOSystem.CustomProperties.CustomProperty4" -Header "Custom property 4" `
    -Expression { $_."EPOComputerProperties.UserProperty4" }
Register-CLIObjectProperty -Type "EPOSystem" -Function "CustomProperties" `
    -Name "EPOSystem.CustomProperties.CustomProperty5" -Header "Custom property 5" `
    -Expression { $_."EPOComputerProperties.UserProperty5" }
Register-CLIObjectProperty -Type "EPOSystem" -Function "CustomProperties" `
    -Name "EPOSystem.CustomProperties.CustomProperty6" -Header "Custom property 6" `
    -Expression { $_."EPOComputerProperties.UserProperty6" }
Register-CLIObjectProperty -Type "EPOSystem" -Function "CustomProperties" `
    -Name "EPOSystem.CustomProperties.CustomProperty7" -Header "Custom property 7" `
    -Expression { $_."EPOComputerProperties.UserProperty7" }
Register-CLIObjectProperty -Type "EPOSystem" -Function "CustomProperties" `
    -Name "EPOSystem.CustomProperties.CustomProperty8" -Header "Custom property 8" `
    -Expression { $_."EPOComputerProperties.UserProperty8" }

# --- EPOSystemPolicies (base view) ---
Register-CLIObjectProperty -Type "EPOSystemPolicies" -Function "" `
    -Name "EPOSystemPolicies.SystemName" -Header "System Name" `
    -Expression { $_."EPOLeafNode.NodeName" }
Register-CLIObjectProperty -Type "EPOSystemPolicies" -Function "" `
    -Name "EPOSystemPolicies.LastCommunication" -Header "Last Communication" `
    -Expression { [datetime]($_."EPOLeafNode.LastUpdate") }

# --- EPOSystemTasks (base view) ---
Register-CLIObjectProperty -Type "EPOSystemTasks" -Function "" `
    -Name "EPOSystemTasks.SystemName" -Header "System Name" `
    -Expression { $_."EPOLeafNode.NodeName" }
Register-CLIObjectProperty -Type "EPOSystemTasks" -Function "" `
    -Name "EPOSystemTasks.LastCommunication" -Header "Last Communication" `
    -Expression { [datetime]($_."EPOLeafNode.LastUpdate") }

# --- EPOSystem, "EPOSystem" view (product versions). The legacy function branched on
#     OS version / OS type; each conditional descriptor is registered with the matching
#     -Filter so the registry reproduces it dynamically. A filter that throws (e.g. a
#     missing attribute) hides its property, like the original "show if present". ---
$fEpoLegacyVSE = { [version]($args[0]."EPOComputerProperties.OSVersion") -lt "6.0.999999999" }
$fEpoEns       = { -not ([version]($args[0]."EPOComputerProperties.OSVersion") -lt "6.0.999999999") }
$fEpoEnsWinMac = {
    if ([version]($args[0]."EPOComputerProperties.OSVersion") -lt "6.0.999999999") { return $false }
    $t = ($args[0]."EPOComputerProperties.OSType").ToLower()
    $t.Contains("windows") -or $t.Contains("mac os") -or $t.Contains("macos")
}
$fEpoEnsLinux  = {
    if ([version]($args[0]."EPOComputerProperties.OSVersion") -lt "6.0.999999999") { return $false }
    $t = ($args[0]."EPOComputerProperties.OSType").ToLower()
    -not ($t.Contains("windows") -or $t.Contains("mac os") -or $t.Contains("macos"))
}

# Base (always shown)
Register-CLIObjectProperty -Type "EPOSystem" -Function "EPOSystem" `
    -Name "EPOSystem.EPOSystem.SystemName" -Header "System Name" `
    -Expression { $_."EPOLeafNode.NodeName" }
Register-CLIObjectProperty -Type "EPOSystem" -Function "EPOSystem" `
    -Name "EPOSystem.EPOSystem.SystemTreeLocation" -Header "System Tree location" `
    -Expression { $_."EPOBranchNode.NodeTextPath2" }
Register-CLIObjectProperty -Type "EPOSystem" -Function "EPOSystem" `
    -Name "EPOSystem.EPOSystem.User" -Header "User" `
    -Expression { $_."EPOComputerProperties.UserName" }
Register-CLIObjectProperty -Type "EPOSystem" -Function "EPOSystem" `
    -Name "EPOSystem.EPOSystem.OSType" -Header "OS Type" `
    -Expression { $_."EPOComputerProperties.OSType" }
Register-CLIObjectProperty -Type "EPOSystem" -Function "EPOSystem" `
    -Name "EPOSystem.EPOSystem.Tags" -Header "Tags" `
    -Expression { $_."EPOLeafNode.Tags" }
Register-CLIObjectProperty -Type "EPOSystem" -Function "EPOSystem" `
    -Name "EPOSystem.EPOSystem.LastCommunication" -Header "Last Communication" `
    -Expression { [datetime]($_."EPOLeafNode.LastUpdate") }
Register-CLIObjectProperty -Type "EPOSystem" -Function "EPOSystem" `
    -Name "EPOSystem.EPOSystem.InstalledProducts" -Header "Installed Products" `
    -Expression { $_."EPOProductPropertyProducts.Products" }
Register-CLIObjectProperty -Type "EPOSystem" -Function "EPOSystem" `
    -Name "EPOSystem.EPOSystem.AgentVersion" -Header "Agent Version" `
    -Expression { $_."EPOProdPropsView_EPOAGENT.productversion" }

# Legacy VirusScan Enterprise (OS version < 6.0.999999999)
Register-CLIObjectProperty -Type "EPOSystem" -Function "EPOSystem" -Filter $fEpoLegacyVSE `
    -Name "EPOSystem.EPOSystem.VirusScanEnterpriseVersion" -Header "VirusScan Enterprise version" `
    -Expression { $_."EPOProdPropsView_VIRUSCAN.productversion" }
Register-CLIObjectProperty -Type "EPOSystem" -Function "EPOSystem" -Filter $fEpoLegacyVSE `
    -Name "EPOSystem.EPOSystem.DATVersionVSE" -Header "DAT Version (VirusScan Enterprise)" `
    -Expression { $_."EPOProdPropsView_VIRUSCAN.datver" }

# ENS (OS version >= 6.0.999999999)
Register-CLIObjectProperty -Type "EPOSystem" -Function "EPOSystem" -Filter $fEpoEns `
    -Name "EPOSystem.EPOSystem.ENSPlatformVersion" -Header "ENS Plateform version" `
    -Expression { $_."EPOProdPropsView_ENDPOINTSECURITYPLATFORM.productversion" }
Register-CLIObjectProperty -Type "EPOSystem" -Function "EPOSystem" -Filter $fEpoEns `
    -Name "EPOSystem.EPOSystem.ENSThreatPreventionVersion" -Header "ENS Threat Prevention version" `
    -Expression { $_."EPOProdPropsView_THREATPREVENTION.productversion" }
Register-CLIObjectProperty -Type "EPOSystem" -Function "EPOSystem" -Filter $fEpoEns `
    -Name "EPOSystem.EPOSystem.ENSAdaptiveThreatProtectionVersion" -Header "ENS Adaptive Threat Protection version" `
    -Expression { $_."EPOProdPropsView_TIECLIENTMETA.productversion" }

# ENS on Windows / macOS
Register-CLIObjectProperty -Type "EPOSystem" -Function "EPOSystem" -Filter $fEpoEnsWinMac `
    -Name "EPOSystem.EPOSystem.AMCoreContentVersion" -Header "AMCore Content version" `
    -Expression { $_."AM_CustomProps.ManifestVersion" }
Register-CLIObjectProperty -Type "EPOSystem" -Function "EPOSystem" -Filter $fEpoEnsWinMac `
    -Name "EPOSystem.EPOSystem.AMCoreContentDate" -Header "AMCore Content date" `
    -Expression { [datetime]($_."AM_CustomProps.AMCoreContentDate") }

# ENS on Linux
Register-CLIObjectProperty -Type "EPOSystem" -Function "EPOSystem" -Filter $fEpoEnsLinux `
    -Name "EPOSystem.EPOSystem.ENSDATVersionLinux" -Header "ENS DAT Version (Linux only)" `
    -Expression { $_."AM_CustomProps.V2DATVersion" }

# --- EPOSystem, "ProtectionStatus" view. Same OS-era branching as the EPOSystem view
#     (reusing the $fEpo* filters above), plus an "ATP installed" filter for the
#     Adaptive Threat Protection rows. ---
$fEpoEnsATP = {
    if ([version]($args[0]."EPOComputerProperties.OSVersion") -lt "6.0.999999999") { return $false }
    $sProducts = $args[0]."EPOProductPropertyProducts.Products"
    if (-not $sProducts) { return $false }
    $sProducts.Split(",").Trim().Contains("Endpoint Security Adaptive Threat Protection")
}

# Base (always shown)
Register-CLIObjectProperty -Type "EPOSystem" -Function "ProtectionStatus" `
    -Name "EPOSystem.ProtectionStatus.SystemName" -Header "System Name" `
    -Expression { $_."EPOLeafNode.NodeName" }
Register-CLIObjectProperty -Type "EPOSystem" -Function "ProtectionStatus" `
    -Name "EPOSystem.ProtectionStatus.LastCommunication" -Header "Last Communication" `
    -Expression { [datetime]($_."EPOLeafNode.LastUpdate") }

# Legacy VirusScan Enterprise (OS version < 6.0.999999999)
Register-CLIObjectProperty -Type "EPOSystem" -Function "ProtectionStatus" -Filter $fEpoLegacyVSE `
    -Name "EPOSystem.ProtectionStatus.VirusScanEnterpriseVersion" -Header "VirusScan Enterprise version" `
    -Expression { $_."EPOProdPropsView_VIRUSCAN.productversion" }
Register-CLIObjectProperty -Type "EPOSystem" -Function "ProtectionStatus" -Filter $fEpoLegacyVSE `
    -Name "EPOSystem.ProtectionStatus.DATVersionVSE" -Header "DAT Version (VirusScan Enterprise)" `
    -Expression { $_."EPOProdPropsView_VIRUSCAN.datver" }

# ENS (OS version >= 6.0.999999999)
Register-CLIObjectProperty -Type "EPOSystem" -Function "ProtectionStatus" -Filter $fEpoEns `
    -Name "EPOSystem.ProtectionStatus.SelfProtection" -Header "Endpoint Security Plateform - Self Protection" `
    -Expression { if ($_."GS_CustomProps.IsSPEnabled" -eq "true") { "Enabled" } else { "Disabled" } }
Register-CLIObjectProperty -Type "EPOSystem" -Function "ProtectionStatus" -Filter $fEpoEns `
    -Name "EPOSystem.ProtectionStatus.OnAccessScan" -Header "ENS Threat Prevention - On Access Scan" `
    -Expression { if ($_."AM_CustomProps.bOASEnabled" -eq "true") { "Enabled" } else { "Disabled" } }
Register-CLIObjectProperty -Type "EPOSystem" -Function "ProtectionStatus" -Filter $fEpoEns `
    -Name "EPOSystem.ProtectionStatus.AMSI" -Header "ENS Threat Prevention - AMSI" `
    -Expression { if ($_."AM_CustomProps.scanUsingAMSIHooks" -eq "true") { "Enabled" } else { "Disabled" } }
Register-CLIObjectProperty -Type "EPOSystem" -Function "ProtectionStatus" -Filter $fEpoEns `
    -Name "EPOSystem.ProtectionStatus.AccessProtection" -Header "ENS Threat Prevention - Access Protection" `
    -Expression { if ($_."AM_CustomProps.bAPEnabled" -eq "true") { "Enabled" } else { "Disabled" } }
Register-CLIObjectProperty -Type "EPOSystem" -Function "ProtectionStatus" -Filter $fEpoEns `
    -Name "EPOSystem.ProtectionStatus.ExploitPrevention" -Header "ENS Threat Prevention - Exploit Prevention" `
    -Expression { if ($_."AM_CustomProps.bBOEnabled" -eq "true") { "Enabled" } else { "Disabled" } }
Register-CLIObjectProperty -Type "EPOSystem" -Function "ProtectionStatus" -Filter $fEpoEns `
    -Name "EPOSystem.ProtectionStatus.ScriptScan" -Header "ENS Threat Prevention - Script Scan" `
    -Expression { if ($_."AM_CustomProps.bScriptScanEnabled" -eq "true") { "Enabled" } else { "Disabled" } }

# ENS on Windows / macOS
Register-CLIObjectProperty -Type "EPOSystem" -Function "ProtectionStatus" -Filter $fEpoEnsWinMac `
    -Name "EPOSystem.ProtectionStatus.AMCoreContentVersion" -Header "AMCore Content version" `
    -Expression { $_."AM_CustomProps.ManifestVersion" }
Register-CLIObjectProperty -Type "EPOSystem" -Function "ProtectionStatus" -Filter $fEpoEnsWinMac `
    -Name "EPOSystem.ProtectionStatus.AMCoreContentDate" -Header "AMCore Content date" `
    -Expression { [datetime]($_."AM_CustomProps.AMCoreContentDate") }

# ENS on Linux
Register-CLIObjectProperty -Type "EPOSystem" -Function "ProtectionStatus" -Filter $fEpoEnsLinux `
    -Name "EPOSystem.ProtectionStatus.DATVersionLinux" -Header "Endpoint Security DAT Version" `
    -Expression { $_."AM_CustomProps.V2DATVersion" }

# ENS Adaptive Threat Protection (only when the ATP product is installed)
Register-CLIObjectProperty -Type "EPOSystem" -Function "ProtectionStatus" -Filter $fEpoEnsATP `
    -Name "EPOSystem.ProtectionStatus.ATP" -Header "ENS Adaptive Threat Protection" `
    -Expression { if ($_."ATP_CustomProps.ATPEnabled" -eq 1) { "Enabled" } else { "Disabled" } }
Register-CLIObjectProperty -Type "EPOSystem" -Function "ProtectionStatus" -Filter $fEpoEnsATP `
    -Name "EPOSystem.ProtectionStatus.ATPRealProtect" -Header "ENS Adaptive Threat Protection - RealProtect" `
    -Expression { if ($_."ATP_CustomProps.RPStaticEnabled" -eq 1) { "Enabled" } else { "Disabled" } }
Register-CLIObjectProperty -Type "EPOSystem" -Function "ProtectionStatus" -Filter $fEpoEnsATP `
    -Name "EPOSystem.ProtectionStatus.ATPRealProtectCloud" -Header "ENS Adaptive Threat Protection - RealProtect Cloud" `
    -Expression { if ($_."ATP_CustomProps.RPEnabled" -eq 1) { "Enabled" } else { "Disabled" } }

# --- "TrellixOnPrem" view on IP / Network objects: content-only (no property block,
#     no base inheritance). Replaces the legacy Get-IP-TrellixOnPrem_ObjectProperties
#     (which returned $null) and its Network / IPRange / IPAddress aliases. ---
foreach ($sIpType in 'IP', 'IPAddress', 'IPRange', 'Network') {
    Register-CLIObjectProperty -Type $sIpType -Function "TrellixOnPrem" `
        -Name "$sIpType.TrellixOnPrem.None" -Empty
}
