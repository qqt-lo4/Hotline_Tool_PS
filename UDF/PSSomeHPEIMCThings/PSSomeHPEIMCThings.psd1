@{
    # Module manifest for PSSomeHPEIMCThings

    # Script module associated with this manifest
    RootModule        = 'PSSomeHPEIMCThings.psm1'

    # Version number of this module
    ModuleVersion     = '1.0.0'

    # ID used to uniquely identify this module
    GUID              = 'c8a41b5e-3d92-4f07-b6e1-7a9f2c830d54'

    # Author of this module
    Author            = 'Loïc Ade'

    # Description of the functionality provided by this module
    Description       = 'HPE IMC (Intelligent Management Center) API wrapper: device management, VLAN operations, fault monitoring, topology, network assets, and resource queries.'

    # Minimum version of PowerShell required by this module
    PowerShellVersion = '5.1'

    # Functions to export from this module
    FunctionsToExport = '*'

    # Cmdlets to export from this module
    CmdletsToExport   = @()

    # Variables to export from this module
    VariablesToExport  = @()

    # Aliases to export from this module
    AliasesToExport    = @()

    # Private data to pass to the module specified in RootModule
    PrivateData       = @{
        PSData = @{
            Tags       = @('HPE', 'IMC', 'Network', 'VLAN', 'Monitoring', 'API')
            ProjectUri = ''
        }
    }
}
