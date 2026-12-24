@{
    # Module manifest for PSSomeSeleniumThings

    # Script module associated with this manifest
    RootModule        = 'PSSomeSeleniumThings.psm1'

    # Version number of this module
    ModuleVersion     = '1.0.0'

    # ID used to uniquely identify this module
    GUID              = '3a9c5d12-b478-4e0f-a6d3-8e1f7c2b90a5'

    # Author of this module
    Author            = 'Loïc Ade'

    # Description of the functionality provided by this module
    Description       = 'Selenium WebDriver utilities: ChromeDriver management, optimized driver and options creation, prerequisites installation, and browser automation helpers.'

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
            Tags       = @('Selenium', 'ChromeDriver', 'WebDriver', 'Browser', 'Automation', 'Chrome')
            ProjectUri = ''
        }
    }
}
