function Convert-ADUserToADUserLockedOutEvents {
    Param(
        [Parameter(Mandatory, Position = 0)]
        [object]$ADUser
    )
    $oConnectInfo = Get-ConnectionInfo -Name "ADRW" 

    $oCredential = New-Object System.Management.Automation.PSCredential($oConnectInfo.Username, $oConnectInfo.Password)
    $aEvents = Get-ADUserLockedOutEvents -ADObject $ADUser -Credential $oCredential
    $hResult = @{
        User = $ADUser
        Events = $aEvents
    }
    $hResult | Add-Member -MemberType ScriptMethod -Name "GroupBySource" -Value {
        $groups = $this.Events | Group-Object -Property { $_.CallerComputerName }
        $aResults = $groups | Select-Object -Property "Name", "Count", @{l = "Last event"; e = {$a = if ($_.Group -is [array]) { $_.Group | Sort-Object -Property "DateTime"} else { $_.Group } ; $a[0].DateTime }}, @{ l = "User" ; e = { $this.User }} 
        $aResults = $aResults | ConvertTo-Hashtable | ForEach-Object { $_.PSTypeNames.Insert(0, "Last User Locked Out Event On Computer") ; $_ }
        return $aResults
    }
    $hResult.PSTypeNames.Insert(0, "AD User Locked Out Events")
    return $hResult
}