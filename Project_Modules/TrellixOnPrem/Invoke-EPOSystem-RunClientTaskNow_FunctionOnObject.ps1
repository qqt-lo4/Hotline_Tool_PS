function Invoke-EPOSystem-RunClientTaskNow_FunctionOnObject {
    Param(
        [Parameter(Mandatory, Position = 0)]
        [object]$EPOSystemAndClientTask
    )
    $sEPOSystemName = $EPOSystemAndClientTask.System."EPOLeafNode.NodeName"
    $sProductId = $EPOSystemAndClientTask.Task.productId
    $sTaskId = $EPOSystemAndClientTask.Task.objectId
    $oTaskResult = Invoke-EPOClientTask -names $sEPOSystemName -productId $sProductId -taskId $sTaskId
    if ($oTaskResult.Status -eq "OK") {
        $aMessage = @(
            "Running $($EPOSystemAndClientTask.Task.objectName) on $sEPOSystemName"
            "Result: $($oTaskResult.Value)"
        )
        Show-ShortMessage -Message $aMessage -MessageColor Green -SeparatorColor Blue
    } else {
        $aMessage = @(
            "Running $($EPOSystemAndClientTask.Task.objectName) on $sEPOSystemName failed"
            "Result: $($oTaskResult.Value)"
        )
        Show-ShortMessage -Message $aMessage -MessageColor Red -SeparatorColor Red
    }
    Return New-DialogResultAction -Action "Back"
}
