@{
    # Module manifest for PSSomeSCCMThings

    # Script module associated with this manifest
    RootModule        = 'PSSomeSCCMThings.psm1'

    # Version number of this module
    ModuleVersion     = '1.0.0'

    # ID used to uniquely identify this module
    GUID              = '4e7b29a1-c835-4d6f-90a2-f1d8e3b56c94'

    # Author of this module
    Author            = 'Loïc Ade'

    # Description of the functionality provided by this module
    Description       = 'SCCM (ConfigMgr) utilities: API connection, computer and resource queries, and primary device/user relationship management.'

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
            Tags       = @('SCCM', 'ConfigMgr', 'MECM', 'Endpoint', 'API')
            ProjectUri = ''
        }
    }
}