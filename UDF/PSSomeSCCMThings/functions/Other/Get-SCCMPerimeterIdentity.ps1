function Get-SCCMPerimeterIdentity {
    <#
    .SYNOPSIS
        Builds the list of NetBIOS "DOMAIN\Name" identity tokens
        from an SCCM-resolved scope (Get-SCCMScopedMembers /
        Export-SCCMConfiguration -ExportScopeToGlobal), suitable
        for feeding into AD lookup helpers (Resolve-ADObject,
        Export-ADSecurityReport -Identity, ...).

    .DESCRIPTION
        Pure shaping helper - no API calls. Takes the
        { Machines, Users } payload that both
        Get-SCCMScopedMembers and Export-SCCMConfiguration's
        scope-export switch produce, and emits a flat string[] of
        DOMAIN\Name tokens. Optionally appends a hardcoded list
        of additional servers (typically out-of-SCCM servers
        added to the perimeter by the orchestrator).

        Token construction:
          - Machines : "$Domain\$Name". The SCCM Domain field
            already carries the NetBIOS short name and the Name
            field is the unqualified hostname.
          - Users    : SCCM SMS_R_User.Name follows the
            "DOMAIN\login (displayName)" convention. Splitting on
            the first space keeps the "DOMAIN\login" prefix that
            AD lookup helpers expect.

    .PARAMETER Scope
        Scope payload (PSCustomObject) with .Machines and .Users
        arrays. Produced by Get-SCCMScopedMembers or by
        Export-SCCMConfiguration's -ExportScopeToGlobal switch
        (which persists to $Global:CMMCSCCMScope).

    .PARAMETER AdditionalServers
        Optional list of extra "DOMAIN\Name" tokens appended to
        the perimeter (e.g. servers managed outside SCCM that
        the audit still cares about).

    .OUTPUTS
        [string[]] - flat token list in "DOMAIN\Name" form.

    .EXAMPLE
        $scope = Get-SCCMScopedMembers -CollectionName @('Biomedical_*')
        $ids   = Get-SCCMPerimeterIdentity -Scope $scope `
                    -AdditionalServers @('CORP\SVR-001')
        Export-ADSecurityReport -FolderPath C:\Exports `
            -ScopeName 'Biomedical' -Identity $ids -Credential $oCred

    .NOTES
        Author  : Loic Ade
        Version : 1.0.0

        1.0.0 (2026-06-04, Loic Ade) - Initial version. Factored
                             out of the CMMC orchestrator so the
                             identity-construction logic ships in
                             one place and stays consistent
                             between the full SCCM export path
                             ($Global:CMMCSCCMScope) and the
                             lightweight Get-SCCMScopedMembers
                             path.
    #>
    [CmdletBinding()]
    Param(
        [Parameter(Mandatory)]
        [object]$Scope,

        [string[]]$AdditionalServers
    )

    Process {
        $aIds = New-Object 'System.Collections.Generic.List[string]'

        foreach ($oM in @($Scope.Machines)) {
            if ($oM.Domain -and $oM.Name) {
                $aIds.Add("$($oM.Domain)\$($oM.Name)")
            }
        }
        foreach ($oU in @($Scope.Users)) {
            if (-not $oU.Name) { continue }
            # "DOMAIN\login (displayName)" -> "DOMAIN\login"
            $sToken = ([string]$oU.Name -split ' ', 2)[0]
            if ($sToken) { $aIds.Add($sToken) }
        }
        foreach ($sExtra in @($AdditionalServers)) {
            if ($sExtra) { $aIds.Add($sExtra) }
        }

        return $aIds.ToArray()
    }
}
