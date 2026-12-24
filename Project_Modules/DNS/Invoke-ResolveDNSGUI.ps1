function Invoke-ResolveDNSGUI {
    Param(
        [Parameter(Position = 0)]
        [object]$InputObject
    )
    $InputString = if ($InputObject.PSTypeNames[0] -eq "DNS_Query") {
        $InputObject.Query
    } elseif ($InputObject -is [string]) {
        $InputObject
    } else {
        ""
    }
    $sHeaderText = if ($InputString) {
        $InputString + " (DNS Advanced)"
    } else {
        "DNS Advanced"
    }
    $aRows = @(
        New-CLIDialogSeparator -AutoLength -Text $sHeaderText -ForegroundColor Blue
    )
    $aRows += if ($InputString) {
        New-CLIDialogTextBox -Header "Query" -Text $InputString
    } else {
        New-CLIDialogTextBox -Header "Query"
    }
    $aRows += @(
        New-CLIDialogObjectsRow -Header "DNS server" -MandatoryRadioButtonValue -Row @(
            New-CLIDialogRadioButton -Text "Default" -Underline 0 -Keyboard D -Enabled $true
            New-CLIDialogRadioButton -Text "Custom" -Underline 3 -Keyboard T
        )
        New-CLIDialogTextBox -Header "Custom Server" 
        New-CLIDialogObjectsRow -Header "DNS record type" -Row @(
            New-CLIDialogRadioButton -Text "A" -Underline 0 -Keyboard A
            New-CLIDialogRadioButton -Text "CNAME" -Underline 1 -Keyboard N
            New-CLIDialogRadioButton -Text "PTR" -Underline 0 -Keyboard P
            New-CLIDialogRadioButton -Text "MX" -Underline 0 -Keyboard M
        )
        New-CLIDialogObjectsRow -Row @(
            New-CLIDialogSpace -Length 18
            New-CLIDialogButton -Text "Ok" -Underline 0 -Validate -Keyboard O
            New-CLIDialogButton -Text "Cancel" -Underline 0 -Cancel -Keyboard C
        )
    )
    $oDialog = New-CLIDialog -Rows $aRows
    $oDialogResult = $oDialog.Invoke()
    Write-Host ""
    if (($oDialogResult.Type -eq "Action") -and ($oDialogResult.Action -eq "Cancel")) {
        return $null
    } else {
        $oDialogResultForm = $oDialogResult.Form.GetValue($true)
        $hResolveDNSArgs = @{
            Name = $oDialogResultForm.textboxQuery
        }
        if ($oDialogResultForm.rowDNSserver -ne "Default") {
            $hResolveDNSArgs.Server = $oDialogResultForm.textboxCustomServer
        }
        if ($oDialogResultForm.rowDNSrecordtype) {
            $hResolveDNSArgs.Type = $oDialogResultForm.rowDNSrecordtype
        }
        $oDNSResolution = Resolve-DnsName @hResolveDNSArgs -ErrorAction SilentlyContinue | Convert-RevolveDNSResult
        $hNewDNSObjectArgs = @{
            Query = $oDialogResultForm.textboxQuery 
            Result = $oDNSResolution
        }
        if ($oDialogResultForm.rowDNSserver -ne "Default") {
            $hNewDNSObjectArgs.CustomDNS = $hResolveDNSArgs.Server
        }
        if ($oDialogResultForm.rowDNSrecordtype) {
            $hNewDNSObjectArgs.QueryType = $oDialogResultForm.rowDNSrecordtype
        }
        return New-DNSObject @hNewDNSObjectArgs
    }
}
