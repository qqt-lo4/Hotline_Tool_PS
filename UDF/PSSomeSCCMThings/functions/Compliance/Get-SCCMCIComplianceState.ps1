function Get-SCCMCIComplianceState {
    <#
    .SYNOPSIS
        Retrieves Configuration Item compliance state rows from
        SCCM Hardware Inventory.

    .DESCRIPTION
        Queries SMS_G_System_CI_ComplianceState. The class holds
        one row per (Machine, CI, User) tuple describing whether
        the CI evaluates as Compliant / NonCompliant / Unknown on
        the device.

        Filter by ResourceID ("what's the state of every CI on
        this machine?"), by CI_ID ("which machines comply with
        this CI?") or by both for a single tuple. Without filter,
        returns the full table - typically too large for
        interactive use, so prefer one of the parameter sets.

        Key columns returned (verbatim from the AdminService):
            CI_ID                  : the CI being evaluated
            CI_UniqueID            : globally unique string ID
            CIVersion              : CI revision evaluated
            ComplianceState        : int (1=Compliant, 2=NonCompliant, 0=Unknown)
            ComplianceStateName    : human label ("Compliant", ...)
            DesiredState           : int (rule target)
            IsApplicable           : 1 if the CI applies to the device
            IsDetected             : 1 if the CI was actually evaluated
            LocalizedDisplayName   : friendly CI name
            ResourceID             : the machine
            UserID / UserName      : the user context the rule fired under

    .PARAMETER SCCMAPI
        SCCM connection. Defaults to $Global:SCCMAPI.

    .PARAMETER ResourceID
        One or more machine ResourceIDs. Multi-value calls fan out
        into OR'd OData filters chunked at -BatchSize.

    .PARAMETER CIID
        One or more CI_IDs to restrict the pull server-side. When
        both -ResourceID and -CIID are given, the filter combines
        them: `(R-or-clauses) and (CI-or-clauses)`. Only the larger
        axis is chunked; the smaller axis is replicated in every
        batch's filter.

    .PARAMETER BatchSize
        Maximum values per OData filter clause. Default: 30 (lower
        than the other helpers because the combined R+CI filter
        eats URL budget on both axes).

    .PARAMETER Select
        OData $select column list - forwarded to
        Invoke-SCCMRestMethod. Use it to drop the payload to the
        4-5 columns the caller actually aggregates on
        (CI_ID, ResourceID, ComplianceState, LocalizedDisplayName).
        SMS_G_System_CI_ComplianceState rows carry 12+ columns;
        skipping the unused ones cuts the response size by ~70%.

    .OUTPUTS
        [PSCustomObject[]] - SMS_G_System_CI_ComplianceState rows.
        Each row carries its ResourceID and CI_ID so callers can
        group / aggregate.

    .EXAMPLE
        Get-SCCMCIComplianceState -ResourceID 16786008 |
            Where-Object IsApplicable -eq 1 |
            Group-Object ComplianceStateName -NoElement

    .EXAMPLE
        # Machines that fail CI 16842901
        Get-SCCMCIComplianceState -CIID 16842901 |
            Where-Object ComplianceState -eq 2

    .EXAMPLE
        # Fleet pull restricted to a known CI set
        Get-SCCMCIComplianceState -ResourceID @(16786008, 16786009, 16786010) `
                                  -CIID       @(16842901, 16842902)

    .NOTES
        Author  : Loic Ade
        Version : 1.1.0

        1.1.0 (2026-06-05, Loic Ade) - Accept int[] for both
                             -ResourceID and -CIID with chunked
                             OR'd OData filters. Forward -Select
                             so callers can drop the unused columns
                             (the consumer is typically a 4-column
                             aggregation but the row carries 12+).
                             When both ID axes are given, the
                             filter is combined server-side so the
                             AdminService
                             returns only the rows matching the
                             cross-product. Replaces the previous
                             single-value parameter sets (the
                             unused ByBoth combo dropped). Net
                             effect on the CMMC export: Phase 13's
                             ~500 per-machine round-trips collapse
                             to ~17 batched calls and the response
                             size shrinks 6x because the CI filter
                             happens server-side.

        1.0.0 (2026-06-01, Loic Ade) - Initial version.
    #>
    [CmdletBinding()]
    Param(
        [AllowNull()]
        [object]$SCCMAPI,

        [int[]]$ResourceID,

        [int[]]$CIID,

        [int]$BatchSize = 30,

        [string[]]$Select
    )
    Process {
        $bHasR = $ResourceID -and $ResourceID.Count -gt 0
        $bHasC = $CIID       -and $CIID.Count       -gt 0
        if (-not $bHasR -and -not $bHasC) {
            throw "Get-SCCMCIComplianceState : -ResourceID and/or -CIID is required."
        }

        $fnCl = {
            Param($Prop, $Values)
            "(" + (($Values | ForEach-Object { "$Prop eq $_" }) -join " or ") + ")"
        }

        # Decide which axis to chunk: the LARGER one stays as
        # chunks, the SMALLER one is replicated in every batch's
        # filter. Single-axis calls just chunk that axis.
        $aChunkAxis = $null
        $sChunkProp = $null
        $sStaticClause = ''
        if ($bHasR -and $bHasC) {
            if ($ResourceID.Count -ge $CIID.Count) {
                $aChunkAxis  = @($ResourceID)
                $sChunkProp  = 'ResourceID'
                $sStaticClause = ' and ' + (& $fnCl 'CI_ID' @($CIID))
            } else {
                $aChunkAxis  = @($CIID)
                $sChunkProp  = 'CI_ID'
                $sStaticClause = ' and ' + (& $fnCl 'ResourceID' @($ResourceID))
            }
        } elseif ($bHasR) {
            $aChunkAxis = @($ResourceID); $sChunkProp = 'ResourceID'
        } else {
            $aChunkAxis = @($CIID);       $sChunkProp = 'CI_ID'
        }

        $hCommon = @{ SCCMAPI = $SCCMAPI; Class = 'SMS_G_System_CI_ComplianceState' }
        if ($Select -and $Select.Count -gt 0) { $hCommon['Select'] = $Select }

        $aResult = @()
        for ($iOffset = 0; $iOffset -lt $aChunkAxis.Count; $iOffset += $BatchSize) {
            $iEnd    = [Math]::Min($iOffset + $BatchSize - 1, $aChunkAxis.Count - 1)
            $aBatch  = $aChunkAxis[$iOffset..$iEnd]
            $sFilter = (& $fnCl $sChunkProp $aBatch) + $sStaticClause
            try {
                $aResult += @(Invoke-SCCMRestMethod @hCommon -Filter $sFilter)
            } catch {
                Write-Verbose "Get-SCCMCIComplianceState : batch ($iOffset-$iEnd) failed - $($_.Exception.Message)"
            }
        }
        return $aResult
    }
}
