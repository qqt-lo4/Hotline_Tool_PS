# ---------------------------------------------------------------------------
# Property registrations for the AD module's object views.
# Runs at module load (dot-sourced by AD.psm1), like _Menu.ps1.
# Migrated views: ADUser (base + LogonInfo), ADComputer, ADGroup,
# ADUserLockedOutEvent. The runtime-built ADObject-AllInfo view is left as-is.
# ---------------------------------------------------------------------------

# Shared regexes used by Path / Managed By / Manager across the AD views.
$sDNRegex = "((?<attrib>(E|CN|OU|DC)=)(?<val>[^,:=/]+)(?<comma>,))+((?<attrib>(E|CN|OU|DC)=)(?<val>[^,:=/]+))"
$sPathRegex = "(?<protocol>[a-zA-Z]+://)?(?<server>[a-zA-Z_.0-6:-]+/)?" + $sDNRegex

# ===== ADUser (base) - from Get-ADUser_ObjectProperties =====
Register-CLIObjectProperty -Type "ADUser" -Function "" `
    -Name "ADUser.Path" -Header "Path" `
    -Expression { $_.adspath } -Options @{ Pattern = $sPathRegex ; ColorGroups = @("val") ; AllMatches = $true }
Register-CLIObjectProperty -Type "ADUser" -Function "" `
    -Name "ADUser.PrincipalName" -Header "Principal Name" `
    -Expression { $_."msDS-PrincipalName" }
Register-CLIObjectProperty -Type "ADUser" -Function "" `
    -Name "ADUser.FirstName" -Header "First Name" `
    -Expression { $_.givenname }
Register-CLIObjectProperty -Type "ADUser" -Function "" `
    -Name "ADUser.LastName" -Header "Last Name" `
    -Expression { $_.sn }
Register-CLIObjectProperty -Type "ADUser" -Function "" `
    -Name "ADUser.DisplayName" -Header "Display Name" `
    -Expression { $_.displayname }
Register-CLIObjectProperty -Type "ADUser" -Function "" `
    -Name "ADUser.Description" -Header "Description" `
    -Expression { $_.description }
Register-CLIObjectProperty -Type "ADUser" -Function "" `
    -Name "ADUser.Title" -Header "Title" `
    -Expression { $_.title }
Register-CLIObjectProperty -Type "ADUser" -Function "" `
    -Name "ADUser.Department" -Header "Department" `
    -Expression { $_.department }
Register-CLIObjectProperty -Type "ADUser" -Function "" `
    -Name "ADUser.Company" -Header "Company" `
    -Expression { $_.company }
Register-CLIObjectProperty -Type "ADUser" -Function "" `
    -Name "ADUser.Office" -Header "Office" `
    -Expression { $_.physicalDeliveryOfficeName }
Register-CLIObjectProperty -Type "ADUser" -Function "" `
    -Name "ADUser.Phone" -Header "Phone" `
    -Expression { $_.telephoneNumber + " " + $_.otherTelephone }
Register-CLIObjectProperty -Type "ADUser" -Function "" `
    -Name "ADUser.Emailaddress" -Header "Email address" `
    -Expression { $_.mail }
Register-CLIObjectProperty -Type "ADUser" -Function "" `
    -Name "ADUser.ManagedBy" -Header "Managed By" `
    -Expression { $_.manager } -Options @{ Pattern = $sPathRegex ; ColorGroups = @("val") ; AllMatches = $true }
Register-CLIObjectProperty -Type "ADUser" -Function "" `
    -Name "ADUser.WhenCreated" -Header "When Created" `
    -Expression { $_.whencreated }
Register-CLIObjectProperty -Type "ADUser" -Function "" `
    -Name "ADUser.CantLogReasons" -Header "Can't Log Reasons" `
    -Expression { (Get-ADUserCantLogReasons $_) -join ", " } -HideIfEmpty -Options @{ TextForegroundColor = "Red" }

# ===== ADUser - LogonInfo view - from Get-ADUser-LogonInfo_ObjectProperties =====
Register-CLIObjectProperty -Type "ADUser" -Function "LogonInfo" `
    -Name "ADUser.LogonInfo.Path" -Header "Path" `
    -Expression { $_.adspath } -Options @{ Pattern = $sPathRegex ; ColorGroups = @("val") ; AllMatches = $true }
Register-CLIObjectProperty -Type "ADUser" -Function "LogonInfo" `
    -Name "ADUser.LogonInfo.SamAccountName" -Header "SamAccountName" `
    -Expression { $_.samaccountname }
Register-CLIObjectProperty -Type "ADUser" -Function "LogonInfo" `
    -Name "ADUser.LogonInfo.AccountDisabled" -Header "Account Disabled" `
    -Expression { Test-ADObjectDisabled $_ } -Options @{ Pattern = "[Tt]rue" ; MatchTextForegroundColor = "Red" }
Register-CLIObjectProperty -Type "ADUser" -Function "LogonInfo" `
    -Name "ADUser.LogonInfo.AccountExpires" -Header "Account Expires" `
    -Expression { $_.accountexpires }
Register-CLIObjectProperty -Type "ADUser" -Function "LogonInfo" `
    -Name "ADUser.LogonInfo.AccountExpired" -Header "Account Expired" `
    -Expression { Test-ADObjectExpired $_ } -Options @{ Pattern = "[Tt]rue" ; MatchTextForegroundColor = "Red" }
Register-CLIObjectProperty -Type "ADUser" -Function "LogonInfo" `
    -Name "ADUser.LogonInfo.PasswordNeverExpires" -Header "Password Never Expires" `
    -Expression { Test-ADUserPasswordNeverExpires $_ }
Register-CLIObjectProperty -Type "ADUser" -Function "LogonInfo" `
    -Name "ADUser.LogonInfo.PasswordCannotChange" -Header "Password Cannot Change" `
    -Expression { Test-ADUserPasswordCannotChange $_ }
Register-CLIObjectProperty -Type "ADUser" -Function "LogonInfo" `
    -Name "ADUser.LogonInfo.PasswordMustChange" -Header "Password Must Change" `
    -Expression { Test-ADUserPasswordMustChange $_ } -Options @{ Pattern = "[Tt]rue" ; MatchTextForegroundColor = "Red" }
Register-CLIObjectProperty -Type "ADUser" -Function "LogonInfo" `
    -Name "ADUser.LogonInfo.PasswordLastSet" -Header "Password Last Set" `
    -Expression { $_.pwdlastset }
Register-CLIObjectProperty -Type "ADUser" -Function "LogonInfo" `
    -Name "ADUser.LogonInfo.UserPasswordExpiryTimeComputed" -Header "User Password Expiry Time Computed" `
    -Expression { $_."msDS-UserPasswordExpiryTimeComputed" }
Register-CLIObjectProperty -Type "ADUser" -Function "LogonInfo" `
    -Name "ADUser.LogonInfo.PasswordExpired" -Header "Password Expired" `
    -Expression { Test-ADUserPasswordExpired $_ } -Options @{ Pattern = "[Tt]rue" ; MatchTextForegroundColor = "Red" }
Register-CLIObjectProperty -Type "ADUser" -Function "LogonInfo" `
    -Name "ADUser.LogonInfo.LastBadPasswordTime" -Header "Last Bad Password Time" `
    -Expression { $_.badpasswordtime }
Register-CLIObjectProperty -Type "ADUser" -Function "LogonInfo" `
    -Name "ADUser.LogonInfo.BadPasswordCount" -Header "Bad Password Count" `
    -Expression { $_.badPwdCount }
Register-CLIObjectProperty -Type "ADUser" -Function "LogonInfo" `
    -Name "ADUser.LogonInfo.LockedOut" -Header "Locked Out" `
    -Expression { Test-ADUserLockedOut $_ } -Options @{ Pattern = "[Tt]rue" ; MatchTextForegroundColor = "Red" }
Register-CLIObjectProperty -Type "ADUser" -Function "LogonInfo" `
    -Name "ADUser.LogonInfo.LastLogOn" -Header "Last Log On" `
    -Expression { $_.lastlogon }
Register-CLIObjectProperty -Type "ADUser" -Function "LogonInfo" `
    -Name "ADUser.LogonInfo.CantLogReasons" -Header "Can't Log Reasons" `
    -Expression { (Get-ADUserCantLogReasons $_) -join ", " } -Options @{ TextForegroundColor = "Red" }

# ===== ADComputer (base) - from Get-ADComputer_ObjectProperties =====
Register-CLIObjectProperty -Type "ADComputer" -Function "" `
    -Name "ADComputer.Path" -Header "Path" `
    -Expression { $_.adspath } -Options @{ Pattern = $sPathRegex ; ColorGroups = @("val") ; AllMatches = $true }
Register-CLIObjectProperty -Type "ADComputer" -Function "" `
    -Name "ADComputer.PrincipalName" -Header "Principal Name" `
    -Expression { $_."msDS-PrincipalName" }
Register-CLIObjectProperty -Type "ADComputer" -Function "" `
    -Name "ADComputer.IP" -Header "IP" `
    -Expression { (Resolve-DnsName $_.name -Type A).IPAddress }
Register-CLIObjectProperty -Type "ADComputer" -Function "" `
    -Name "ADComputer.Description" -Header "Description" `
    -Expression { $_.description }
Register-CLIObjectProperty -Type "ADComputer" -Function "" `
    -Name "ADComputer.Location" -Header "Location" `
    -Expression { $_.location }
Register-CLIObjectProperty -Type "ADComputer" -Function "" `
    -Name "ADComputer.OperatingSystem" -Header "Operating System" `
    -Expression { $_.operatingSystem }
Register-CLIObjectProperty -Type "ADComputer" -Function "" `
    -Name "ADComputer.OperatingSystemVersion" -Header "Operating System Version" `
    -Expression { $_.operatingSystemVersion }
Register-CLIObjectProperty -Type "ADComputer" -Function "" `
    -Name "ADComputer.ManagedBy" -Header "Managed By" `
    -Expression { $_.managedBy } -Options @{ Pattern = $sPathRegex ; ColorGroups = @("val") ; AllMatches = $true }
Register-CLIObjectProperty -Type "ADComputer" -Function "" `
    -Name "ADComputer.WhenCreated" -Header "When Created" `
    -Expression { $_.whencreated }

# ===== ADGroup (base) - from Get-ADGroup_ObjectProperties =====
Register-CLIObjectProperty -Type "ADGroup" -Function "" `
    -Name "ADGroup.Path" -Header "Path" `
    -Expression { $_.adspath } -Options @{ Pattern = $sPathRegex ; ColorGroups = @("val") ; AllMatches = $true }
Register-CLIObjectProperty -Type "ADGroup" -Function "" `
    -Name "ADGroup.PrincipalName" -Header "Principal Name" `
    -Expression { $_."msDS-PrincipalName" }
Register-CLIObjectProperty -Type "ADGroup" -Function "" `
    -Name "ADGroup.Description" -Header "Description" `
    -Expression { $_.description }
Register-CLIObjectProperty -Type "ADGroup" -Function "" `
    -Name "ADGroup.Emailaddress" -Header "Email address" `
    -Expression { $_.mail }
Register-CLIObjectProperty -Type "ADGroup" -Function "" `
    -Name "ADGroup.ManagedBy" -Header "Managed By" `
    -Expression { $_.manager } -Options @{ Pattern = $sPathRegex ; ColorGroups = @("val") ; AllMatches = $true }
Register-CLIObjectProperty -Type "ADGroup" -Function "" `
    -Name "ADGroup.WhenCreated" -Header "When Created" `
    -Expression { $_.whencreated }

# ===== ADUserLockedOutEvent (base) - from Get-ADUserLockedOutEvent_ObjectProperties =====
Register-CLIObjectProperty -Type "ADUserLockedOutEvent" -Function "" `
    -Name "ADUserLockedOutEvent.EventID" -Header "Event ID" `
    -Expression { $_.Event.System.EventID }
Register-CLIObjectProperty -Type "ADUserLockedOutEvent" -Function "" `
    -Name "ADUserLockedOutEvent.Version" -Header "Version" `
    -Expression { $_.Event.System.Version }
Register-CLIObjectProperty -Type "ADUserLockedOutEvent" -Function "" `
    -Name "ADUserLockedOutEvent.Level" -Header "Level" `
    -Expression { $_.Event.System.Level }
Register-CLIObjectProperty -Type "ADUserLockedOutEvent" -Function "" `
    -Name "ADUserLockedOutEvent.Task" -Header "Task" `
    -Expression { $_.Event.System.Task }
Register-CLIObjectProperty -Type "ADUserLockedOutEvent" -Function "" `
    -Name "ADUserLockedOutEvent.OpCode" -Header "OpCode" `
    -Expression { $_.Event.System.OpCode }
Register-CLIObjectProperty -Type "ADUserLockedOutEvent" -Function "" `
    -Name "ADUserLockedOutEvent.Keywords" -Header "Keywords" `
    -Expression { $_.Event.System.Keywords }
Register-CLIObjectProperty -Type "ADUserLockedOutEvent" -Function "" `
    -Name "ADUserLockedOutEvent.TimeCreated" -Header "Time Created" `
    -Expression { [datetime]$_.Event.System.TimeCreated.SystemTime }
Register-CLIObjectProperty -Type "ADUserLockedOutEvent" -Function "" `
    -Name "ADUserLockedOutEvent.EventRecordID" -Header "Event Record ID" `
    -Expression { $_.Event.System.EventRecordID }
Register-CLIObjectProperty -Type "ADUserLockedOutEvent" -Function "" `
    -Name "ADUserLockedOutEvent.ExecutionProcessID" -Header "Execution Process ID" `
    -Expression { $_.Event.System.Execution.ProcessID }
Register-CLIObjectProperty -Type "ADUserLockedOutEvent" -Function "" `
    -Name "ADUserLockedOutEvent.ExecutionThreadID" -Header "Execution Thread ID" `
    -Expression { $_.Event.System.Execution.ThreadID }
Register-CLIObjectProperty -Type "ADUserLockedOutEvent" -Function "" `
    -Name "ADUserLockedOutEvent.Channel" -Header "Channel" `
    -Expression { $_.Event.System.Channel }
Register-CLIObjectProperty -Type "ADUserLockedOutEvent" -Function "" `
    -Name "ADUserLockedOutEvent.Computer" -Header "Computer" `
    -Expression { $_.Event.System.Computer }
Register-CLIObjectProperty -Type "ADUserLockedOutEvent" -Function "" `
    -Name "ADUserLockedOutEvent.SubjectSecurityID" -Header "Subject Security ID" `
    -Expression { $_.Event.EventData.SubjectUserSid }
Register-CLIObjectProperty -Type "ADUserLockedOutEvent" -Function "" `
    -Name "ADUserLockedOutEvent.SubjectAccountName" -Header "Subject Account Name" `
    -Expression { $_.Event.EventData.SubjectUserName }
Register-CLIObjectProperty -Type "ADUserLockedOutEvent" -Function "" `
    -Name "ADUserLockedOutEvent.SubjectAccountDomain" -Header "Subject Account Domain" `
    -Expression { $_.Event.EventData.SubjectDomainName }
Register-CLIObjectProperty -Type "ADUserLockedOutEvent" -Function "" `
    -Name "ADUserLockedOutEvent.SubjectLogonID" -Header "Subject Logon ID" `
    -Expression { $_.Event.EventData.SubjectLogonId }
Register-CLIObjectProperty -Type "ADUserLockedOutEvent" -Function "" `
    -Name "ADUserLockedOutEvent.LockedOutAccountSID" -Header "Locked Out Account SID" `
    -Expression { $_.Event.EventData.TargetSid }
Register-CLIObjectProperty -Type "ADUserLockedOutEvent" -Function "" `
    -Name "ADUserLockedOutEvent.LockedOutAccountName" -Header "Locked Out Account Name" `
    -Expression { $_.Event.EventData.TargetUserName }
Register-CLIObjectProperty -Type "ADUserLockedOutEvent" -Function "" `
    -Name "ADUserLockedOutEvent.CallerComputerName" -Header "Caller Computer Name" `
    -Expression { $_.Event.EventData.TargetDomainName }
