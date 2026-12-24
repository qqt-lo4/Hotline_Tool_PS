function ConvertTo-SCCMODataFilter {
    <#
    .SYNOPSIS
        Translates a PowerShell-style wildcard pattern into an OData
        filter clause for the SCCM AdminService REST API.

    .DESCRIPTION
        The AdminService doesn't support PowerShell -like syntax
        natively, but it does expose the OData string functions
        startswith / endswith / contains plus the strict eq.

        This function maps the common wildcard shapes:

            "Foo*"  -> startswith(<Prop>, 'Foo')
            "*Foo"  -> endswith  (<Prop>, 'Foo')
            "*Foo*" -> contains  (<Prop>, 'Foo')
            "Foo"   -> <Prop> eq 'Foo'

        and returns the resulting clause as a string ready to drop
        into the Invoke-SCCMRestMethod -Filter argument. Single
        quotes inside the literal are doubled (OData escape) and
        URL-encoded as %27 so the caller can concatenate without
        re-escaping. Any embedded percent signs are URL-encoded too.

        Patterns with more than one wildcard ("Foo*Bar*Baz") have
        no clean OData equivalent and throw - it's the caller's
        job to either restrict its pattern to one of the supported
        shapes, or do a broader query and -like client-side.

    .PARAMETER Property
        The OData property name on the left side of the filter
        clause (e.g. "Name", "CollectionID").

    .PARAMETER Pattern
        The PowerShell-style wildcard pattern. Pass an exact value
        for an eq filter.

    .OUTPUTS
        [string] - the filter clause. Throws on multi-wildcard
                   patterns the function cannot render exactly.

    .EXAMPLE
        ConvertTo-SCCMODataFilter -Property 'Name' -Pattern 'PR-WKS-*'
        # -> startswith(Name,%27PR-WKS-%27)

    .EXAMPLE
        ConvertTo-SCCMODataFilter -Property 'CollectionID' -Pattern 'SMS00001'
        # -> CollectionID eq %27SMS00001%27

    .NOTES
        Author  : Loic Ade
        Version : 1.0.0

        1.0.0 (2026-05-29, Loic Ade) - Initial version. Centralised
                             the wildcard -> OData translation that
                             previously lived inline in
                             Get-SCCMComputer and Get-UserMachine-
                             Relationship. Multi-wildcard patterns
                             throw instead of returning $null:
                             callers should either restrict to one
                             wildcard or do a broader query + -like
                             client-side themselves.
    #>
    [CmdletBinding()]
    Param(
        [Parameter(Mandatory, Position = 0)]
        [string]$Property,

        [Parameter(Mandatory, Position = 1)]
        [string]$Pattern
    )

    Process {
        # OData literal escape: ' -> '' (double the apostrophe). The
        # URL-encoding step then converts the literal apostrophe to
        # %27 ready for concatenation into the query string.
        function Convert-Literal {
            Param([string]$V)
            $V = $V -replace "'", "''"
            $V = $V -replace '%', '%25'
            return ($V -replace "'", '%27')
        }

        # Single-trailing-wildcard: Foo* -> startswith
        if ($Pattern -match '^([^*]+)\*$') {
            $sLit = Convert-Literal $Matches[1]
            return "startswith($Property,%27$sLit%27)"
        }
        # Single-leading-wildcard: *Foo -> endswith
        if ($Pattern -match '^\*([^*]+)$') {
            $sLit = Convert-Literal $Matches[1]
            return "endswith($Property,%27$sLit%27)"
        }
        # Bracketed-wildcard: *Foo* -> contains
        if ($Pattern -match '^\*([^*]+)\*$') {
            $sLit = Convert-Literal $Matches[1]
            return "contains($Property,%27$sLit%27)"
        }
        # No wildcard at all -> strict equality
        if ($Pattern -notmatch '\*') {
            $sLit = Convert-Literal $Pattern
            return "$Property eq %27$sLit%27"
        }
        # Multi-wildcard pattern (e.g. "Foo*Bar*Baz") has no clean
        # OData equivalent. The caller chose to be specific via the
        # wildcards but the AdminService can't enforce them; refuse
        # rather than silently degrade. Caller's job to either pick
        # one of the supported shapes or query broader and -like
        # locally.
        throw "ConvertTo-SCCMODataFilter : pattern '$Pattern' has more than one wildcard; OData supports only single-wildcard or exact patterns."
    }
}
