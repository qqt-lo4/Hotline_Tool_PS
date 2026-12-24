function Convert-RevolveDNSResult {
    Param(
        [Parameter(Mandatory, Position = 0, ValueFromPipeline)]
        [object]$DNSResult
    )
    Process {
        if ($DNSResult.PSObject.TypeNames[0] -like "*DnsRecord*") {
            $defaultDisplaySet = @('Query','Type','TTL')
            $aProperties = @{
                l = "Query"
                e = { $_.Name }
            }, "Type", "TTL"
            if ($DNSResult.Type -eq "MX") {
                $defaultDisplaySet += 'Preference'
                $aProperties += "Preference"
            }
            $defaultDisplaySet += 'Value'
            $sPropertyValue = ($DNSResult.PSObject.Properties | Where-Object { $_.MemberType -eq "Property" } | Where-Object {
                $_.Name -notin @("Name", "Type", "CharacterSet", "Section", "DataLength", "TTL", "Preference")
            }).Name
            $aProperties += @{
                l = "Value"
                e = { $DNSResult.($sPropertyValue.ToString()) }
            }
            $oResult = $DNSResult | Select-Object -Property $aProperties
            $oResult | Add-Member -NotePropertyName "Object" -NotePropertyValue $DNSResult
            $defaultDisplayPropertySet = New-Object System.Management.Automation.PSPropertySet('DefaultDisplayPropertySet',[string[]]$defaultDisplaySet)
            $PSStandardMembers = [System.Management.Automation.PSMemberInfo[]]@($defaultDisplayPropertySet)
            $oResult | Add-Member MemberSet PSStandardMembers $PSStandardMembers
            $oResult.PSObject.TypeNames.Insert(0, "DNS Record")
            #$oResult.PSObject.TypeNames.Insert(0, "DNS Record " + $DNSResult.Type)
            $oResult
        } else {
            throw [System.ArgumentException] "Unsupported argument type"
        }
    }
}
