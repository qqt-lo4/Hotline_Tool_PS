function Get-EPOSystemPolicies_ObjectContent {
    Param (
        [Parameter(Mandatory, Position = 0)]
        [object]$EPOSystemPolicies
    )
    $hResult = @{
        PropertyName = "Policies"
        Properties = @(@{l = "Product"; e = { $_."EPOAssignedPolicy.Product"}},   
                       @{l = "Type"; e = {$_."EPOAssignedPolicy.Type"}}, 
                       @{l = "Name"; e = {$_."EPOAssignedPolicy.Name"}}, 
                       @{l = "Up to date"; e = {$_."EPOAssignedPolicy.upToDate"}})
        Sort = @("EPOAssignedPolicy.Product", "EPOAssignedPolicy.Type", "EPOAssignedPolicy.Name")
        Value = $EPOSystemPolicies.Policies
        EmptyMessage = "No policies found"
        FriendlyPropertyName = "EPO System policies"
    }
    return $hResult
}
