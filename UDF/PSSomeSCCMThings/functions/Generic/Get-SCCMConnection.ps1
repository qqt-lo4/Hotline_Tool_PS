function Get-SCCMConnection {
    <#
    .SYNOPSIS
        Resolves the SCCM connection object from the parameter or
        from the $Global:SCCMAPI fallback.

    .DESCRIPTION
        Used internally by every Get-SCCM* / Invoke-SCCMRestMethod
        cmdlet to accept either an explicit -SCCMAPI or fall back to
        $Global:SCCMAPI. Throws when no connection is available, so
        downstream callers can assume the result is non-null.

    .PARAMETER SCCMAPI
        The SCCM connection object built by Connect-SCCMAPI. If
        $null, falls back to $Global:SCCMAPI.

    .OUTPUTS
        The resolved SCCM connection object.

    .EXAMPLE
        $oCx = Get-SCCMConnection -SCCMAPI $maybe
        $oCx.CallAPI('SMS_Collection', $null)

    .NOTES
        Author  : Loic Ade
        Version : 1.0.0
    #>
    [CmdletBinding()]
    Param(
        [object]$SCCMAPI
    )

    Process {
        if ($null -ne $SCCMAPI)         { return $SCCMAPI }
        if ($null -ne $Global:SCCMAPI)  { return $Global:SCCMAPI }
        throw "No SCCM connection available. Use Connect-SCCMAPI -GlobalVar first or pass -SCCMAPI explicitly."
    }
}
