function New-DNSObject {
    Param(
        [string]$Query,
        [string[]]$CustomDNS,
        [AllowNull()]
        [object[]]$Result,
        [Microsoft.DnsClient.Commands.RecordType]$QueryType
    )
    $hValue = @{
        Query = $Query
    }
    if ($CustomDNS) {
        $hValue.DNS = "Custom"
        $hValue.Servers = $CustomDNS
    } else {
        $hValue.DNS = "Default"
        $hValue.Servers = Get-NICDNSServers -Status Up
    }
    $hValue.QueryType = $QueryType
    $hValue.Result = $Result
    $hValue.PSTypeNames.Insert(0, "DNS_Query")
    $hValue | Add-Member -MemberType ScriptMethod -Name "ToString" -Force -Value {
        return $this.Query.ToString()
    }
    $hValue | Add-Member -MemberType ScriptMethod -Name "Refresh" -Value {
        $hResolveDNSArgs = @{
            Name = $this.Query.ToString()
            ErrorAction = "SilentlyContinue"
        }
        if ($this.DNS -ne "Default") {
            $hResolveDNSArgs.Server = $this.Result.CustomDNS
        }
        if ($this.QueryType) {
            $hResolveDNSArgs.Type = $this.QueryType
        }
        $this.Result = Resolve-DnsName @hResolveDNSArgs | Convert-RevolveDNSResult
    }
    return $hValue
}
