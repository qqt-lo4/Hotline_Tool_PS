# ---------------------------------------------------------------------------
# Menu registration for the AD module.
# Declares this module's menu buttons in the global registry at load time.
# Migrated types: ADGroup, ADComputer, ADUser, ADUser views (Manager /
# ManagedObjects / ManagedUsers), ADObject (MemberOf), ADUserLockedOutEvent.
# Cross-module contributions (SCCMPrimaryUser, SCCMRemoteControl, ADPrimaryUser, Sessions, custom modules) live in those modules.
# ---------------------------------------------------------------------------

# ===== ADGroup (base) =====
Register-CLIMenuButton -Type "ADGroup" -Function "" -MenuRow "Edit group" `
    -Name "ADGroup.EditGroup.Add" -Text "Add &item" -Keyboard "I" `
    -Object { Add-ADGroupMember_GUI $args[0] }
Register-CLIMenuButton -Type "ADGroup" -Function "" -MenuRow "Edit group" `
    -Name "ADGroup.EditGroup.Remove" -Text "&Remove item" -Keyboard "R" `
    -Object { Remove-ADGroupMember_GUI $args[0] }
Register-CLIMenuButton -Type "ADGroup" -Function "" -MenuRow "Display" `
    -Name "ADGroup.Display.AllDetails" -Text "All group &details" -Keyboard "D" `
    -Object { Show-CLIDialogObject $args[0] "AllInfo" }

# ===== ADComputer (base) =====
Register-CLIMenuButton -Type "ADComputer" -Function "" -MenuRow "Display" `
    -Name "ADComputer.Display.BasicInfo" -Text "Basic i&nfo" `
    -Object { Show-CLIDialogObject $args[0] }
Register-CLIMenuButton -Type "ADComputer" -Function "" -MenuRow "Display" `
    -Name "ADComputer.Display.AllInfo" -Text "All info" `
    -Object { Show-CLIDialogObject $args[0] "AllInfo" }
Register-CLIMenuButton -Type "ADComputer" -Function "" -MenuRow "Display" `
    -Name "ADComputer.Display.MemberOf" -Text "&Member of" `
    -Object { Show-CLIDialogObject $args[0] "MemberOf" }
Register-CLIMenuButton -Type "ADComputer" -Function "" -MenuRow "Edit" `
    -Name "ADComputer.Edit.EnableDisable" -Text "E&nable/Disable" `
    -Object { Set-ADObjectEnableDisable_GUI $args[0] }

# ===== ADUser (base + LogonInfo + AllInfo views, like the legacy aliases) =====
$adUserViews = @("", "LogonInfo", "AllInfo")
Register-CLIMenuButton -Type "ADUser" -Function $adUserViews -MenuRow "Display" `
    -Name "ADUser.Display.BasicInfo" -Text "Basic &info" `
    -Object { Show-CLIDialogObject $args[0] }
Register-CLIMenuButton -Type "ADUser" -Function $adUserViews -MenuRow "Display" `
    -Name "ADUser.Display.FullInfo" -Text "&Full info" `
    -Object { Show-CLIDialogObject $args[0] "All Info" }
Register-CLIMenuButton -Type "ADUser" -Function $adUserViews -MenuRow "Display" `
    -Name "ADUser.Display.LogonInfo" -Text "&Logon info" `
    -Object { Show-CLIDialogObject $args[0] "Logon Info" }
Register-CLIMenuButton -Type "ADUser" -Function $adUserViews -MenuRow "Display" `
    -Name "ADUser.Display.MemberOf" -Text "&Member of" `
    -Object { Show-CLIDialogObject $args[0] "Member Of" }
Register-CLIMenuButton -Type "ADUser" -Function $adUserViews -MenuRow "Display" `
    -Name "ADUser.Display.LockedOutEvents" -Text "Locked &Out Events" `
    -Object { Show-CLIDialogObject $args[0] "AD User Locked Out Events" }

Register-CLIMenuButton -Type "ADUser" -Function $adUserViews -MenuRow "Edit" `
    -Name "ADUser.Edit.Unlock" -Text "&Unlock user" `
    -Object { Unlock-User_GUI $args[0] }
Register-CLIMenuButton -Type "ADUser" -Function $adUserViews -MenuRow "Edit" `
    -Name "ADUser.Edit.ResetPassword" -Text "&Reset Password" `
    -Object { Invoke-ResetPassword $args[0] }
Register-CLIMenuButton -Type "ADUser" -Function $adUserViews -MenuRow "Edit" `
    -Name "ADUser.Edit.EnableDisable" -Text "E&nable/Disable" `
    -Object { Set-ADObjectEnableDisable_GUI $args[0] }
Register-CLIMenuButton -Type "ADUser" -Function $adUserViews -MenuRow "Edit" `
    -Name "ADUser.Edit.Expiration" -Text "E&xpiration" `
    -Object { Set-ADObjectExpiration_GUI $args[0] }

Register-CLIMenuButton -Type "ADUser" -Function $adUserViews -MenuRow "Manager" `
    -Name "ADUser.Manager.GoTo" -Text "Go to manager" `
    -Object { Show-CLIDialogObject $args[0] "Manager" }
Register-CLIMenuButton -Type "ADUser" -Function $adUserViews -MenuRow "Manager" `
    -Name "ADUser.Manager.ListManagedUsers" -Text "List managed users" `
    -Object { Show-CLIDialogObject $args[0] "Managed Users" }
Register-CLIMenuButton -Type "ADUser" -Function $adUserViews -MenuRow "Manager" `
    -Name "ADUser.Manager.ManagedObjects" -Text "Display Managed objects" `
    -Object { Show-CLIDialogObject $args[0] "Managed Objects" }

# ===== ADUser - Manager view =====
Register-CLIMenuButton -Type "ADUser" -Function "Manager" -MenuRow "Manager" `
    -Name "ADUser.ManagerView.Edit" -Text "E&dit" -Keyboard "D" `
    -Object { Set-ADObjectManager_GUI $args[0] }
Register-CLIMenuButton -Type "ADUser" -Function "Manager" -MenuRow "Manager" `
    -Name "ADUser.ManagerView.Remove" -Text "&Remove" -Keyboard "R" `
    -Object { Reset-ADObjectManager_GUI $args[0] }

# ===== ADUser - ManagedObjects view =====
Register-CLIMenuButton -Type "ADUser" -Function "ManagedObjects" -MenuRow "Manager" `
    -Name "ADUser.ManagedObjects.Add" -Text "A&dd" -Keyboard "A" `
    -Object { Show-ShortMessage -Message "Not yet implemented" -MessageColor Yellow -SeparatorColor White }
Register-CLIMenuButton -Type "ADUser" -Function "ManagedObjects" -MenuRow "Manager" `
    -Name "ADUser.ManagedObjects.Replace" -Text "Rep&lace" -Keyboard "L" `
    -Object { Set-ADObjectManager_GUI $args[0] }
Register-CLIMenuButton -Type "ADUser" -Function "ManagedObjects" -MenuRow "Manager" `
    -Name "ADUser.ManagedObjects.Remove" -Text "&Remove" -Keyboard "R" `
    -Object { Reset-ADObjectManager_GUI $args[0] }

# ===== ADUser - ManagedUsers view =====
Register-CLIMenuButton -Type "ADUser" -Function "ManagedUsers" -MenuRow "Manager" `
    -Name "ADUser.ManagedUsers.Add" -Text "A&dd" -Keyboard "A" `
    -Object { Add-ADUserManagedUsers_GUI $args[0] }
Register-CLIMenuButton -Type "ADUser" -Function "ManagedUsers" -MenuRow "Manager" `
    -Name "ADUser.ManagedUsers.Replace" -Text "Rep&lace" -Keyboard "L" `
    -Object { Update-ADUserManagedUsers_GUI $args[0] }
Register-CLIMenuButton -Type "ADUser" -Function "ManagedUsers" -MenuRow "Manager" `
    -Name "ADUser.ManagedUsers.Remove" -Text "&Remove" -Keyboard "R" `
    -Object { Remove-ADUserManagedUsers_GUI $args[0] }

# ===== ADObject - MemberOf view (applies to ADUser/ADComputer/ADGroup via the
#       ADObject token they all carry) =====
Register-CLIMenuButton -Type "ADObject" -Function "MemberOf" -MenuRow "Member Of" `
    -Name "ADObject.MemberOf.Add" -Text "Add" -Underline 1 -Keyboard "D" `
    -Object { Add-ADObjectMemberOf_GUI $args[0] }
Register-CLIMenuButton -Type "ADObject" -Function "MemberOf" -MenuRow "Member Of" `
    -Name "ADObject.MemberOf.Remove" -Text "Remove" -Underline 0 -Keyboard "R" `
    -Object { Remove-ADObjectMemberOf_GUI $args[0] }

# ===== AD User Locked Out Event (single) =====
Register-CLIMenuButton -Type "ADUserLockedOutEvent" -Function "" -MenuRow "Event" `
    -Name "ADUserLockedOutEvent.Investigate" -Text "&Investigate on remote computer" -Keyboard "I" `
    -Object { Show-ShortMessage "Not implemented yet" -MessageColor Yellow -SeparatorColor White }
Register-CLIMenuButton -Type "ADUserLockedOutEvent" -Function "" -MenuRow "Event" `
    -Name "ADUserLockedOutEvent.GoToComputer" -Text "Go to &computer" -Keyboard "C" `
    -Object {
        $sComputerName = $args[0].Event.EventData.TargetDomainName
        $oADComputer = Get-ADObject -Identity $sComputerName
        if ($oADComputer) {
            Show-CLIDialogObject $oADComputer
        } else {
            Show-ShortMessage "$sComputerName not found in Active Directory" -MessageColor Yellow -SeparatorColor White
        }
    }
Register-CLIMenuButton -Type "ADUserLockedOutEvent" -Function "" -MenuRow "Event" `
    -Name "ADUserLockedOutEvent.TrySessionClose" -Text "&Try session close" -Keyboard "T" `
    -Object { Show-ShortMessage "Not implemented yet" -MessageColor Yellow -SeparatorColor White }
