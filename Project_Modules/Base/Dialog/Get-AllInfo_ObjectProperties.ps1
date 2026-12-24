function Get-AllInfo_ObjectProperties {
    <#
    .SYNOPSIS
        Generic "All info" property list: every property of any object.

    .DESCRIPTION
        Type-agnostic property descriptor provider for the object dialog engine's
        "AllInfo" view. The engine resolves it by convention as the function-only
        Get-<Func>_ObjectProperties fallback, so any object displayed with the "AllInfo"
        view lists all of its properties (sorted by name) regardless of type. A type can
        still override with its own Get-<Type>-AllInfo_ObjectProperties, which the engine
        consults first.

        Any dictionary (hashtable or ordered dictionary - the engine's AD-style objects
        are ordered dictionaries) is first cast to a [pscustomobject] so its keys are
        enumerated as properties; a raw dictionary would otherwise expose its CLR members
        (Count, Keys, Values, ...) instead of its entries. The value expressions still
        run against the original object (key access works on the dictionary).

    .PARAMETER Object
        The object whose properties are listed.

    .OUTPUTS
        Property descriptors (@{N; E}) - one per property of the object.

    .NOTES
        Author  : Loïc Ade
        Version : 1.0.0

        CHANGELOG:

        Version 1.0.0 - 2026-06-17 - Loïc Ade
            - Initial release. Generic replacement for the per-type
              Get-ADObject-AllInfo (with its ADUser/ADComputer/ADGroup aliases) and
              Get-CheckPointEPSOnPrem-AllInfo functions, which were identical dumps. The
              engine now resolves this single Get-AllInfo_ObjectProperties for the
              "AllInfo" view of any type.
            - Fixed the dictionary handling of the former Get-ADObject-AllInfo, which
              was effectively broken for AD objects: it tested [hashtable] (an AD object
              is an ordered dictionary, not a Hashtable) and cast $oObject (still $null)
              instead of $Object - so an AD object listed its CLR members
              (Count/Keys/Values/...) instead of its attributes. Now casts any
              [System.Collections.IDictionary] ($Object) to a pscustomobject.
    #>
    Param(
        [Parameter(Mandatory, Position = 0)]
        [object]$Object
    )
    $oObject = if ($Object -is [System.Collections.IDictionary]) {
        [pscustomobject]$Object
    } else {
        $Object
    }
    $aProperties = $oObject.PSObject.Properties | ForEach-Object {
        @{N = $_.Name ; E = [scriptblock]::Create("`$_.""$($_.Name)""") }
    } | Sort-Object { $_.N }
    return $aProperties
}
