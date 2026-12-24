function Edit-EPOSystemTags {
    Param(
        [Parameter(Mandatory, Position = 0)]
        [object]$EPOSystem
    )
    $aExistingTags = $EPOSystem."EPOLeafNode.Tags".ToString().Split(",") | ForEach-Object { $_.Trim() }
    $aTags = Find-EPOSystemTag
    # was Select-CLIDialogObject
    $aSelectedTags = Select-CLIDialogObjectInArray $aTags -SelectedColumns @("tagName", "tagId", "tagNotes") -MultiSelect `
                                        -SelectedObjectsUniqueProperty "tagName" -SelectedObjects $aExistingTags `
                                        -Sort "tagName" -ItemsPerPage 20
    if ($aSelectedTags.Type -eq "Action") {
        if ($aSelectedTags.Action -eq "Back") {
            return
        } elseif ($aSelectedTags.Action -eq "Exit") {
            return $aSelectedTags
        }
    }
    $aTagsToDelete = $aExistingTags | Where-Object { $_ -notin $aSelectedTags.Value.tagName }
    $aTagsToAdd = $aSelectedTags.Value.tagName | Where-Object { $_ -notin $aExistingTags }
    if (($aTagsToDelete -eq $null) -and ($aTagsToAdd -eq $null)) {
        Write-Host "Nothing was changed" -ForegroundColor Green
        Invoke-Pause -MessageColor Blue
    } else {
        Write-Host "These changes will be applied on $($EPOSystem."EPOLeafNode.NodeName"):" -ForegroundColor Green
        Write-Host ("Tags to delete : " + ($aTagsToDelete -join ", "))
        Write-Host ("Tags to add : " + ($aTagsToAdd -join ", "))
        Write-Host ""
            $d = Invoke-YesNoCLIDialog -Message "Do you confirm applying these changes?" -YN 
        if ($d -eq "Yes") {
            foreach ($sTag in $aTagsToDelete) {
                Clear-EPOSystemTag -names $EPOSystem."EPOLeafNode.NodeName" -tagName $sTag | Out-Null
            }
            foreach ($sTag in $aTagsToAdd) {
                Set-EPOSystemTag -Names $EPOSystem."EPOLeafNode.NodeName" -tagName $sTag | Out-Null
            }
            Write-Host "Operation done successfully" -ForegroundColor Green
            Invoke-Pause -MessageColor Blue
            return New-DialogResultAction -Action "Refresh"
        }
    }
}