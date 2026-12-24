function Get-CheckPointEPSOnPrem-Policies_ObjectContent {
    Param (
        [Parameter(Mandatory, Position = 0)]
        [object]$Object
    )
    $aValue = Get-EPSComputerPolicies -Computer $Object 
    $aValue = $aValue | Sort-Object -Property "FeatureName"
    $hResult = @{
        PropertyName = "Policies"
        Properties = @(
            @{l = "Feature" ; e = { $_.FeatureName }}
            @{l = "Policy"; e = { $_.PolicyName } ; AutoWidth = $true}
            @{l = "Deployed Version"; e = {$_.DeployedVersionPolicy}}
            @{l = "Enforced Version"; e = {$_.EnforcedVersionPolicy}}    
        )
        Value = $aValue
    }
    return $hResult
}
