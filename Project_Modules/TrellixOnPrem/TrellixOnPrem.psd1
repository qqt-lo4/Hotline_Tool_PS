@{
    RootModule        = 'TrellixOnPrem.psm1'
    ModuleVersion     = '1.0.0'
    GUID              = '6edce08f-154c-44ee-b151-f46d05e3e95a'
    Author            = 'Loic Ade'
    Description       = 'Hotline_tool project module: TrellixOnPrem.'
    PowerShellVersion = '5.1'
    FunctionsToExport = '*'
    CmdletsToExport   = @()
    VariablesToExport = @()
    AliasesToExport   = '*'
    # Project modules this module needs (see Get-ProjectModuleRequirement): the
    # agent actions (force communication, custom property) come from McAfee.
    PrivateData       = @{
        HotlineTool = @{
            RequiredProjectModules = @('McAfee')
        }
    }
}
