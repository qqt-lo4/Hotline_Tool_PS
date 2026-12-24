function Get-EPOSystem-RunClientTaskNow_ObjectContent {
    Param (
        [Parameter(Mandatory, Position = 0)]
        [object]$EPOSystem
    )
    $sName = Get-HotlineToolObjectName $EPOSystem
    $aTasks = Get-EPOSystemClientTask -Name $sName -IgnoreROTasks
    $aTasksAndSystem = @()
    foreach ($oTask in $aTasks) {
        $oTaskAndSystem = @{
            Task = $oTask
            System = $EPOSystem
        }
        $oTaskAndSystem.PSTypeNames.Insert(0, "EPOSystemAndClientTask")
        $aTasksAndSystem += $oTaskAndSystem
    }
    $hResult = @{
        PropertyName = "RunClientTaskNow"
        Properties = @(
            @{l="Task"; e={$_.Task.objectName}}
            @{l="Product";e={$_.Task.productName}}
            @{l="Category"; e={$_.Task.typeName.Split(":")[1].Trim()}}
        )
        Value = $aTasksAndSystem
        EmptyMessage = "No tasks defined in ePO"
        FriendlyPropertyName = "Run Client Task Now"
    }
    return $hResult
}
