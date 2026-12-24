function Find-TrellixOnPrem_EPOSystem_SearchMenuObject {
    $hValues = @{
        Type = "TrellixOnPrem_EPOSystem"
        Name = "Find System"
        Category = "Trellix ePO On-Premise"
        Keyboard = [System.ConsoleKey]::T
        Underline = 13
        Properties = @(
            @{N="System"; E={$_."EPOComputerProperties.ComputerName"}}
            @{N="Domain"; E={$_."EPOComputerProperties.DomainName"}}
            @{N="User"; E={$_."EPOComputerProperties.UserName"}}
            @{N="IP"; E={$_."EPOComputerProperties.IPAddress"}}
            @{N="Last Update"; E={([datetime]($_."EPOLeafNode.LastUpdate")).ToString("yyyy-MM-dd")}}
            @{N="Tags"; E={$_."EPOLeafNode.Tags"}}
        )
        DialogContent = @(
            New-CLIDialogTextBox -Header "Search" -Name "searchText" -HeaderSeparator " :  "
            New-CLIDialogObjectsRow -Row @(
                New-CLIDialogCheckBox -Text "Search Name Only" -Name searchNameOnly -Keyboard N -Underline 7
            ) -InvisibleHeader
        )
        Function = Get-Function "Find-EPOSystem"
        SearchResultsType = "EPOSystem Search Results"
        SearchProperty = "searchText"
        Connect = "Connect-McAfee_ProjectAPI"
    }
    $hValues | Add-Member -MemberType ScriptMethod -Name "GetDialog" -Value {
        return New-SearchCustomObjectDialog -Title $this.Name -SearchParameters $this.DialogContent
    }
    return $hValues
}
