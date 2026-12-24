function Convert-NetworkToChangeMask {
    Param(
        [Parameter(Mandatory, Position = 0)]
        [object]$Network
    )
    $sMaskv4Regex = "^(?<maskv4>(((255\.){3}(255|254|252|248|240|224|192|128|0+))|((255\.){2}(255|254|252|248|240|224|192|128|0+)\.0)|((255\.)(255|254|252|248|240|224|192|128|0+)(\.0+){2})|((255|254|252|248|240|224|192|128|0+)(\.0+){3})))$"
    $sMaskLengthV4Regex = "^(?<masklengthv4>([1-2]?[0-9])|3[0-2])$"
    $oDialog = New-CLIDialog -Rows @(
        New-CLIDialogSeparator -Text ($Network.ToString() + " (Change Mask To)") -Length 50
        New-CLIDialogTextBox -Header "New Mask" -Regex ($sMaskv4Regex + "|" + $sMaskLengthV4Regex) -Name "NewMask" -HeaderSeparator " :  "
        New-CLIDialogObjectsRow -InvisibleHeader -Row @(
            New-CLIDialogButton -Text "Ok" -Keyboard O -Underline 0 -Validate 
            New-CLIDialogButton -Text "Cancel" -Keyboard C -Underline 0 -Cancel
        )
    )
    $oDialogResult = Invoke-CLIDialog -InputObject $oDialog -Validate -Execute
    $hNewMask = $oDialogResult.DialogResult.Form.GetValue($true)
    $oNewMask = New-NetworkMaskv4Object -InputMask $hNewMask.NewMask
    $hResult = @{
        NetworkBefore = $Network
        NewMask = $oNewMask
        NetworkAfter = $Network.ChangeMask($oNewMask.GetMaskLength())
        Category = "Network Mask Changed"
        Name = $Network.ToString()
    }
    $hResult.PSTypeNames.Insert(0, "Network Mask Changed")
    return $hResult
}