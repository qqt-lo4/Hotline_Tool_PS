@{
    RootModule        = 'ADPrimaryUser.psm1'
    ModuleVersion     = '1.0.0'
    GUID              = '1b282541-0054-4bce-8194-e20ea3fc1736'
    Author            = 'Loic Ade'
    Description       = 'Hotline_tool project module: Active Directory primary users and primary computers (msDS-PrimaryComputer).'
    PowerShellVersion = '5.1'
    FunctionsToExport = '*'
    CmdletsToExport   = @()
    VariablesToExport = @()
    AliasesToExport   = '*'
    # Project modules this module needs (see Get-ProjectModuleRequirement): not
    # loaded, and unloaded at runtime, when one of them is disabled.
    PrivateData       = @{
        HotlineTool = @{
            RequiredProjectModules = @('AD')
        }
    }
}
