function Update-DomainConfigFile {
    # Writes one top-level section of the domain config file
    # (input\domain_<USERDNSDOMAIN>.json) and keeps every other section as it is
    # in the file. Never write $Global:Config here: it is the merge of the app,
    # user and domain files, so saving it would copy user values into the domain.
    #   -Merge: merge the keys of -Value into the existing section instead of
    #           replacing the section.
    Param(
        [Parameter(Mandatory, Position = 0)]
        [string]$Section,
        [Parameter(Mandatory, Position = 1)]
        [System.Collections.IDictionary]$Value,
        [switch]$Merge
    )
    $sPath = Join-Path (Get-ScriptDir -InputDir) "domain_$($env:USERDNSDOMAIN).json"
    $hContent = @{}
    if (Test-Path -Path $sPath -PathType Leaf) {
        $sJson = Get-Content -Path $sPath -Raw
        if ($sJson -and $sJson.Trim()) {
            # A file that does not parse throws: better than overwriting it.
            $hContent = $sJson | ConvertFrom-Json | ConvertTo-Hashtable
        }
    }
    if ($Merge -and ($hContent[$Section] -is [System.Collections.IDictionary])) {
        foreach ($sKey in @($Value.Keys)) {
            $hContent[$Section][$sKey] = $Value[$sKey]
        }
    } else {
        $hContent[$Section] = $Value
    }
    # UTF8 with BOM whatever the PowerShell version (see Exit-ThisScript).
    $sResult = $hContent | ConvertTo-Json -Depth 10
    $UTF8WithBomEncoding = New-Object System.Text.UTF8Encoding $true
    [System.IO.File]::WriteAllLines($sPath, $sResult, $UTF8WithBomEncoding)
}
