function Get-EPOSystemSearchResults_ObjectContent {
    Param (
        [Parameter(Mandatory, Position = 0)]
        [object]$EPOSystemSearchResults
    )
    $hResult = @{
        PropertyName = "Content"
        Properties = $EPOSystemSearchResults.Parameters.Properties
        Value = $EPOSystemSearchResults.Content
        EmptyMessage = "No results found"
        FriendlyPropertyName = "EPOSystem Search Results"
    }
    return $hResult
}
