function Invoke-FindCustomObject {
    Param(
        [Parameter(Mandatory, Position = 0)]
        [string]$Type
    )
    $fSearchParam = Get-Function "Find-$Type`_SearchMenuObject"
    $oSearchParam = . $fSearchParam
    if ($oSearchParam.Connect) {
        $fConnect = Get-Function $oSearchParam.Connect
        $oConnectionResult = . $fConnect
        if ($oConnectionResult.PSTypeNames[0] -eq "DialogResult.Action.Cancel") {
            return $null
        }
    }
    $oDialog = $oSearchParam.GetDialog()
    while ($true) {
        $oDialogResult = Invoke-CLIDialog $oDialog -Execute
        switch -Wildcard ($oDialogResult.PSTypeNames[0]) {
            "DialogResult.Action.Exit" {
                return $oDialogResult
            }
            "DialogResult.Action.Back" {
                if ($oDialogResult.Depth -eq 0) {
                    $oDialogResult.Depth += 1
                    return $oDialogResult
                }
            }
            "DialogResult.Action.Validate" {
                $hSearchParameters = $oDialogResult.DialogResult.Form.GetValue($true)
                $aSearchResults = . $oSearchParam.Function @hSearchParameters
                $oSearchObject = @{
                    Name = $hSearchParameters."$($oSearchParam.SearchProperty)"
                    Parameters = $oSearchParam
                    Content = $aSearchResults
                }
                $sSearchResultsType = $oSearchParam.SearchResultsType
                $oSearchObject.PSTypeNames.Insert(0, $sSearchResultsType)
                $oObjectGUI = Show-CLIDialogObject $oSearchObject
                switch -Wildcard ($oObjectGUI.PSTypeNames[0]) {
                    "DialogResult.Action.Exit" {
                        return $oObjectGUI
                    }
                    "DialogResult.Action.Back" {
                        if ($oObjectGUI.Depth -eq 0) {
                            $oObjectGUI.Depth += 1
                            return $oObjectGUI
                        }
                    }        
                }
            }
        }
    }
}