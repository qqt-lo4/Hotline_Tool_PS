function New-SearchCustomObjectDialog {
    Param(
        [Parameter(Mandatory, Position = 0)]
        [string]$Title,
        [Parameter(Mandatory, Position = 1)]
        [object[]]$SearchParameters
    )
    return New-CLIDialog -Rows @(
        New-CLIDialogSeparator -AutoLength -Text $Title
        $SearchParameters
        New-CLIDialogText -Text "" -AddNewLine
        New-CLIDialogObjectsRow -InvisibleHeader -Row @(
            New-CLIDialogButton -Text "Run Search" -Keyboard R -Validate -Underline 0
        )
        New-CLIDialogSeparator -AutoLength
        New-CLIDialogObjectsRow -Row @(Get-GoTo_ProjectMenu -OnlyButtons)
        New-CLIDialogSeparator -AutoLength
    )
}