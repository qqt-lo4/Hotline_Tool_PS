function Get-EPOSystemPolicies_ObjectName {
    Param(
        [Parameter(Mandatory, Position = 0)]
        [object]$Object
    )
    return $Object."EPOLeafNode.NodeName"
}
