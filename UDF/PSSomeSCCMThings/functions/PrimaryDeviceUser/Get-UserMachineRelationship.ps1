function Get-UserMachineRelationship {
    <#
    .SYNOPSIS
        Queries SCCM user-machine relationships, single or batched.

    .DESCRIPTION
        Retrieves user-machine relationship entries from SCCM's
        SMS_UserMachineRelationship WMI class. Can search by one or
        many domain users, or by one or many machine names. Returns
        enriched objects with decoded source types (Administrator,
        Usage Agent, OSD, etc.).

        Batch behaviour:
          - Both -DomainUser and -Machine accept a string[].
          - Inputs are split into chunks of -BatchSize values and each
            chunk is sent as one OData call:
                ($prop eq 'v1' or $prop eq 'v2' or ...)
          - Switched from `contains()` to `eq` to avoid substring
            false-positives in batches (e.g. PC-001 matching PC-0010).
            All known callers pass exact-form values.

    .PARAMETER SCCMAPI
        SCCM API connection (from Connect-SCCMAPI). Defaults to
        $Global:SCCMAPI.

    .PARAMETER DomainUser
        One or more domain-qualified usernames (e.g. "CONTOSO\jdoe").

    .PARAMETER Machine
        One or more computer names (e.g. "PC-001").

    .PARAMETER BatchSize
        Maximum number of values per OData request. Default: 50.
        Keeps URL length safely under typical IIS / AdminService
        URL limits even with worst-case names.

    .OUTPUTS
        [PSCustomObject[]]. Relationship objects with Machine, User,
        Active, Sources, CreationTime, and Object properties.

    .EXAMPLE
        Get-UserMachineRelationship -DomainUser "CONTOSO\jdoe"

    .EXAMPLE
        Get-UserMachineRelationship -Machine @('PC-001','PC-002','PC-003')

    .NOTES
        Author  : Loïc Ade
        Version : 1.1.0

        1.1.0 (2026-06-05, Loïc Ade) - Accept string[] for DomainUser
                             and Machine. Add OR'd batch filter with
                             chunking via -BatchSize. Switch from
                             contains() to eq for exact match - all
                             known callers pass exact identifiers.

        1.0.0 - Initial release.
    #>

    Param(
        [AllowNull()]
        [object]$SCCMAPI,
        [Parameter(Mandatory, ParameterSetName = "UniqueUserName")]
        [ValidatePattern("^[a-zA-Z0-9_.-]+\\[a-zA-Z0-9_.-]+$")]
        [string[]]$DomainUser,
        [Parameter(Mandatory, ParameterSetName = "ResourceName")]
        [string[]]$Machine,
        [int]$BatchSize = 50
    )
    Begin {
        $sProperty, $aValues = if ($PSCmdlet.ParameterSetName -eq "UniqueUserName") {
            # OData backslash escape required for DOMAIN\login.
            "UniqueUserName", @($DomainUser | ForEach-Object { $_.Replace('\', '\\') })
        } else {
            "ResourceName", @($Machine)
        }
    }
    Process {
        $aResult = @()
        if ($aValues.Count -eq 0) { return $aResult }

        $defaultDisplaySet = 'Machine','User','Active','Sources','CreationTime'
        $defaultDisplayPropertySet = New-Object System.Management.Automation.PSPropertySet("DefaultDisplayPropertySet",[string[]]$defaultDisplaySet)
        $PSStandardMembers = [System.Management.Automation.PSMemberInfo[]]@($defaultDisplayPropertySet)

        for ($iOffset = 0; $iOffset -lt $aValues.Count; $iOffset += $BatchSize) {
            $iEnd = [Math]::Min($iOffset + $BatchSize - 1, $aValues.Count - 1)
            $aBatch = $aValues[$iOffset..$iEnd]
            $aClauses = $aBatch | ForEach-Object { "$sProperty eq %27$_%27" }
            $sFilter = "(" + ($aClauses -join " or ") + ")"
            $oAPIValue = Invoke-SCCMRestMethod -SCCMAPI $SCCMAPI -Class 'SMS_UserMachineRelationship' -Filter $sFilter
            foreach ($oItem in $oAPIValue) {
                $oItemResult = [pscustomobject]@{
                    Machine = $oItem.ResourceName
                    User = $oItem.UniqueUserName
                    Active = $oItem.IsActive
                    # https://learn.microsoft.com/en-us/mem/configmgr/develop/reference/core/clients/manage/sms_usermachinerelationship-server-wmi-class
                    Sources = [pscustomobject]@{
                        "Self-service portal" = (1 -in $oItem.Sources)
                        Administrator = (2 -in $oItem.Sources)
                        "Usage Agent" = (4 -in $oItem.Sources)
                        "Device Management" = (5 -in $oItem.Sources)
                        "OSD" = (6 -in $oItem.Sources)
                        "Fast install" = (7 -in $oItem.Sources)
                        "Exchange Server connector" = (8 -in $oItem.Sources)
                        "Secure usage agent" = (9 -in $oItem.Sources)
                    }
                    CreationTime = $oItem.CreationTime
                    Object = $oItem
                }
                $oItemResult | Add-Member MemberSet PSStandardMembers $PSStandardMembers
                $aResult += $oItemResult
            }
        }
        return $aResult
    }
}