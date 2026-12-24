function Get-EPOSystemTasks_ObjectContent {
    Param (
        [Parameter(Mandatory, Position = 0)]
        [object]$EPOSystemPolicies
    )
    $hResult = @{
        PropertyName = "Tasks"
        Properties = @(@{l = "Product"; e = { $_."EPOTaskAppliedTasks.ProductName"}},   
                       @{l = "Type"; e = {$_."EPOTaskAppliedTasks.Type"}}, 
                       @{l = "Name"; e = {$_."EPOTaskAppliedTasks.Name"}}, 
                       @{l = "Up to date"; e = {$_."EPOTaskAppliedTasks.upToDate"}})
        Sort = @("EPOTaskAppliedTasks.ProductName", "EPOTaskAppliedTasks.Type", "EPOTaskAppliedTasks.Name")
        Value = $EPOSystemPolicies.Tasks
        EmptyMessage = "No tasks found"
        FriendlyPropertyName = "EPO System tasks"
    }
    return $hResult
}
