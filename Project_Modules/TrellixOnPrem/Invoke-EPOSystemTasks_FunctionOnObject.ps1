function Invoke-EPOSystemTasks_FunctionOnObject {
    Param(
        [Parameter(Mandatory, Position = 0)]
        [object]$EPOSystemTask
    )
    $sEPOSystemName = $EPOSystemTask."EPOLeafNode.NodeName"
    $sEPOSystemId = $EPOSystemTask."EPOLeafNode.AutoID"
    $sProductId = $EPOSystemTask."EPOTaskAppliedTasks.ProductCode"
    $sTaskId = $EPOSystemTask."EPOTaskAppliedTasks.ObjectId"
    $sTaskName = $EPOSystemTask."EPOTaskAppliedTasks.Name"
    $oTaskResult = Invoke-EPOClientTask -names $sEPOSystemName -productId $sProductId -taskId $sTaskId
    if ($oTaskResult.Status -eq "OK") {
        $aMessage = @(
            "Running $sTaskName on $sEPOSystemName"
            "Result: $($oTaskResult.Value)"
        )
        Show-ShortMessage -Message $aMessage -MessageColor Green -SeparatorColor Blue
    } else {
        $aMessage = @(
            "Running $sTaskName on $sEPOSystemName failed"
            "Result: $($oTaskResult.Value)"
        )
        Show-ShortMessage -Message $aMessage -MessageColor Red -SeparatorColor Red
    }
    Return New-DialogResultAction -Action "Back"
}
