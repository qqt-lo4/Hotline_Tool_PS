function Get-SCCMScopedMembers {
    <#
    .SYNOPSIS
        Resolves a set of SCCM collections to their (deduplicated)
        device + user members, optionally enriched with discovery
        timestamps and identity fields.

    .DESCRIPTION
        Higher-level helper used by audit / CMMC orchestrators that
        need to compute a "perimeter" of users and devices from one
        or more SCCM collections without paying the cost of a full
        Export-SCCMConfiguration run.

        Process:
          1. Resolve each CollectionName (wildcards passed through
             to Get-SCCMCollection)
          2. Pull membership rows via Get-SCCMCollectionMember,
             deduplicating by ResourceID across collections
          3. Optionally expand: user -> primary device, or
             device -> primary user
          4. Optionally enrich machines (Get-SCCMComputer per
             ResourceID: OS / LastLogon / LastSeen / CreatedAt /
             LastUser / ClientVer / IsObsolete / IsVirtual) and
             users (Get-SCCMUser per ResourceID: DisplayName /
             Email / IsDisabled)

        Returned object plugs straight into the scoped AD security
        report's -Users / -Computers parameters (with a Domain\Name
        join for users), or persists to $Global:CMMCSCCMScope for
        cross-tool orchestration.

    .PARAMETER SCCMAPI
        SCCM connection. Defaults to $Global:SCCMAPI.

    .PARAMETER CollectionName
        One or more collection name patterns (wildcards allowed).
        Multiple patterns are unioned.

    .PARAMETER ResolveUsersToPrimaryDevices
        Expand user-type members into their administrator-assigned
        primary devices (added to the Machines set).

    .PARAMETER ResolveMachinesToPrimaryUsers
        Expand device-type members into their administrator-
        assigned primary users (added to the Users set as
        synthetic entries with no ResourceID).

    .PARAMETER EnrichMachines
        Run Get-SCCMComputer per device to attach CreatedAt /
        LastLogon / LastSeen / OS / LastUser / ClientVer /
        IsObsolete / IsVirtual. Adds ~150 ms per machine.

    .PARAMETER EnrichUsers
        Run Get-SCCMUser per user to attach DisplayName / Email /
        IsDisabled. Adds ~150 ms per user.

    .OUTPUTS
        PSCustomObject with:
            Machines    : [PSCustomObject[]] device members (RT=5)
            Users       : [PSCustomObject[]] user members (RT=4)
            Collections : [PSCustomObject[]] resolved input
                          collections (Name, CollectionID,
                          CollectionType, MemberCount)
            ResolvedAt  : [DateTime] when this view was built

    .EXAMPLE
        $scope = Get-SCCMScopedMembers `
            -CollectionName @('Biomedical_Computers','EPM-Biomedical_Users') `
            -EnrichMachines -EnrichUsers

        $scope.Machines.Count   # 482
        $scope.Users.Count      # 558

    .EXAMPLE
        # Feed the perimeter into the scoped AD security report.
        $scope = Get-SCCMScopedMembers -CollectionName @('Biomedical_*')
        Export-ADSecurityReport -FolderPath C:\Exports `
            -ScopeName 'Biomedical' `
            -Computers ($scope.Machines.Name + @('FRDC01','FRDC02')) `
            -Users     ($scope.Users | ForEach-Object { ([string]$_.Name -split ' ', 2)[0] })

    .NOTES
        Author  : Loic Ade
        Version : 1.0.0

        1.0.0 (2026-06-03, Loic Ade) - Initial version. Factored
                             out of Export-SCCMConfiguration so
                             scoped exports (CMMC AD security,
                             future per-perimeter reports) can
                             reuse the "resolve collections to
                             member set" logic without running the
                             full 30-minute SCCM HTML export.
    #>
    [CmdletBinding()]
    Param(
        [AllowNull()]
        [object]$SCCMAPI,

        [Parameter(Mandatory, Position = 0)]
        [string[]]$CollectionName,

        [switch]$ResolveUsersToPrimaryDevices,
        [switch]$ResolveMachinesToPrimaryUsers,
        [switch]$EnrichMachines,
        [switch]$EnrichUsers
    )
    Process {
        # 1. Resolve collections ------------------------------------
        $aCols     = New-Object 'System.Collections.Generic.List[psobject]'
        $hSeenCols = @{}
        foreach ($sPat in $CollectionName) {
            try {
                foreach ($oC in @(Get-SCCMCollection -SCCMAPI $SCCMAPI -Name $sPat)) {
                    if ($hSeenCols.ContainsKey($oC.CollectionID)) { continue }
                    $hSeenCols[$oC.CollectionID] = $true
                    $aCols.Add([PSCustomObject]@{
                        Name           = $oC.Name
                        CollectionID   = $oC.CollectionID
                        CollectionType = $oC.CollectionType
                        MemberCount    = $oC.MemberCount
                    })
                }
            } catch {
                Write-Warning "Get-SCCMScopedMembers : Get-SCCMCollection '$sPat' - $($_.Exception.Message)"
            }
        }

        # 2. Resolve membership -------------------------------------
        $hMachineSet = @{}
        $hUserSet    = @{}
        foreach ($oC in $aCols) {
            try {
                foreach ($oM in @(Get-SCCMCollectionMember -SCCMAPI $SCCMAPI -CollectionID $oC.CollectionID)) {
                    if ($oM.ResourceType -eq 5 -and -not $hMachineSet.ContainsKey($oM.ResourceID)) {
                        $hMachineSet[$oM.ResourceID] = [PSCustomObject]@{
                            ResourceID = $oM.ResourceID
                            Name       = $oM.Name
                            Domain     = $oM.Domain
                        }
                    } elseif ($oM.ResourceType -eq 4 -and -not $hUserSet.ContainsKey($oM.ResourceID)) {
                        $hUserSet[$oM.ResourceID] = [PSCustomObject]@{
                            ResourceID = $oM.ResourceID
                            Name       = $oM.Name
                            Domain     = $oM.Domain
                        }
                    }
                }
            } catch {
                Write-Warning "Get-SCCMScopedMembers : Get-SCCMCollectionMember $($oC.CollectionID) - $($_.Exception.Message)"
            }
        }

        # 3. Resolve users -> primary devices (optional) ------------
        if ($ResolveUsersToPrimaryDevices -and $hUserSet.Count -gt 0) {
            foreach ($oU in @($hUserSet.Values)) {
                # SCCM Name for user-collection members is
                # "DOMAIN\login (displayName)" - first-space split
                # yields the canonical UniqueUserName (DOMAIN\login).
                $sUserName = if ($oU.Name) { ([string]$oU.Name -split ' ', 2)[0] } else { $null }
                if (-not $sUserName) { continue }
                try {
                    foreach ($oR in @(Get-PrimaryDevice -SCCMAPI $SCCMAPI -DomainUser $sUserName)) {
                        $oDev = @(Get-SCCMComputer -SCCMAPI $SCCMAPI -Name $oR.Machine) | Select-Object -First 1
                        if ($oDev -and -not $hMachineSet.ContainsKey($oDev.ResourceID)) {
                            $hMachineSet[$oDev.ResourceID] = [PSCustomObject]@{
                                ResourceID = $oDev.ResourceID
                                Name       = $oDev.Name
                                Domain     = $oDev.ResourceDomainORWorkgroup
                            }
                        }
                    }
                } catch {
                    Write-Warning "Get-SCCMScopedMembers : Get-PrimaryDevice($sUserName) - $($_.Exception.Message)"
                }
            }
        }

        # 4. Resolve machines -> primary users (optional) -----------
        if ($ResolveMachinesToPrimaryUsers -and $hMachineSet.Count -gt 0) {
            foreach ($oD in @($hMachineSet.Values)) {
                try {
                    foreach ($oR in @(Get-PrimaryUser -SCCMAPI $SCCMAPI -Machine $oD.Name)) {
                        $aParts = $oR.User -split '\\'
                        if ($aParts.Count -ne 2) { continue }
                        $sKey = "__resolved__$($oR.User)"
                        if (-not $hUserSet.ContainsKey($sKey)) {
                            $hUserSet[$sKey] = [PSCustomObject]@{
                                ResourceID = $null
                                Name       = $aParts[1]
                                Domain     = $aParts[0]
                            }
                        }
                    }
                } catch {
                    Write-Warning "Get-SCCMScopedMembers : Get-PrimaryUser($($oD.Name)) - $($_.Exception.Message)"
                }
            }
        }

        # 5. Enrich machines (Get-SCCMComputer, batched) -----------
        if ($EnrichMachines -and $hMachineSet.Count -gt 0) {
            try {
                $aIds  = @($hMachineSet.Keys)
                $aRows = @(Get-SCCMComputer -SCCMAPI $SCCMAPI -ResourceID $aIds)
                $hRowsById = @{}
                foreach ($oR in $aRows) { $hRowsById[[int]$oR.ResourceID] = $oR }
                foreach ($iId in $aIds) {
                    $oR = $hRowsById[[int]$iId]
                    if (-not $oR) { continue }
                    $sCreated   = $oR.CreationDate
                    $sLastLogon = $oR.LastLogonTimestamp
                    $sLastSeen  = $null
                    if ($oR.AgentTime) {
                        $sLastSeen = @($oR.AgentTime) | Sort-Object -Descending | Select-Object -First 1
                    }
                    $sOs = $oR.OperatingSystemNameandVersion
                    if ($oR.Build -and $sOs) { $sOs = "$sOs ($($oR.Build))" }
                    $bObsolete = if ([int]$oR.Obsolete         -eq 1) { $true } else { $false }
                    $bVirtual  = if ([int]$oR.IsVirtualMachine -eq 1) { $true } else { $false }

                    $hMachineSet[$iId] | Add-Member -NotePropertyName 'CreatedAt'  -NotePropertyValue $sCreated                  -Force
                    $hMachineSet[$iId] | Add-Member -NotePropertyName 'LastLogon'  -NotePropertyValue $sLastLogon                -Force
                    $hMachineSet[$iId] | Add-Member -NotePropertyName 'LastSeen'   -NotePropertyValue $sLastSeen                 -Force
                    $hMachineSet[$iId] | Add-Member -NotePropertyName 'OS'         -NotePropertyValue $sOs                       -Force
                    $hMachineSet[$iId] | Add-Member -NotePropertyName 'LastUser'   -NotePropertyValue $oR.LastLogonUserName      -Force
                    $hMachineSet[$iId] | Add-Member -NotePropertyName 'ClientVer'  -NotePropertyValue $oR.ClientVersion          -Force
                    $hMachineSet[$iId] | Add-Member -NotePropertyName 'IsObsolete' -NotePropertyValue $bObsolete                 -Force
                    $hMachineSet[$iId] | Add-Member -NotePropertyName 'IsVirtual'  -NotePropertyValue $bVirtual                  -Force
                }
            } catch {
                Write-Warning "Get-SCCMScopedMembers : Get-SCCMComputer batch - $($_.Exception.Message)"
            }
        }

        # 6. Enrich users (Get-SCCMUser, batched) ------------------
        if ($EnrichUsers -and $hUserSet.Count -gt 0) {
            # Skip synthetic primary-user entries (no ResourceID,
            # name-only) produced by -ResolveMachinesToPrimaryUsers.
            $aUserKeys = @($hUserSet.Keys | Where-Object { $hUserSet[$_].ResourceID })
            if ($aUserKeys.Count -gt 0) {
                try {
                    $aIds  = @($aUserKeys | ForEach-Object { [int]$hUserSet[$_].ResourceID })
                    $aRows = @(Get-SCCMUser -SCCMAPI $SCCMAPI -ResourceID $aIds)
                    $hRowsById = @{}
                    foreach ($oR in $aRows) { $hRowsById[[int]$oR.ResourceID] = $oR }
                    foreach ($iId in $aUserKeys) {
                        $oR = $hRowsById[[int]$hUserSet[$iId].ResourceID]
                        if (-not $oR) { continue }
                        $sEmail = if ($oR.Mail) { $oR.Mail }
                                  elseif ($oR.MailUserName) { $oR.MailUserName }
                                  elseif ($oR.UserPrincipalName) { $oR.UserPrincipalName }
                                  else { $null }
                        $sDisplay = if ($oR.FullUserName) { $oR.FullUserName } else { $null }
                        $bDisabled = $false
                        if ($null -ne $oR.UserAccountControl) {
                            # ACCOUNTDISABLE = 0x2.
                            $bDisabled = (([int]$oR.UserAccountControl) -band 2) -ne 0
                        }
                        $hUserSet[$iId] | Add-Member -NotePropertyName 'DisplayName' -NotePropertyValue $sDisplay  -Force
                        $hUserSet[$iId] | Add-Member -NotePropertyName 'Email'       -NotePropertyValue $sEmail    -Force
                        $hUserSet[$iId] | Add-Member -NotePropertyName 'IsDisabled'  -NotePropertyValue $bDisabled -Force
                    }
                } catch {
                    Write-Warning "Get-SCCMScopedMembers : Get-SCCMUser batch - $($_.Exception.Message)"
                }
            }
        }

        return [PSCustomObject]@{
            Machines    = @($hMachineSet.Values)
            Users       = @($hUserSet.Values)
            Collections = @($aCols)
            ResolvedAt  = Get-Date
        }
    }
}
