function Get-ProjectModuleRequirement {
    # Returns the project modules a module folder depends on, declared in its
    # manifest (<Folder>\<Folder>.psd1):
    #     PrivateData = @{ HotlineTool = @{ RequiredProjectModules = @('AD') } }
    # PowerShell's own RequiredModules is not used: it would look for a module
    # named "AD" in PSModulePath instead of the tool's module folders.
    Param(
        [Parameter(Mandatory, Position = 0)]
        [string]$Path
    )
    $sName = Split-Path -Path $Path -Leaf
    $sManifest = Join-Path $Path "$sName.psd1"
    # Emits the names one by one: callers collect them with @(...).
    if (-not (Test-Path -Path $sManifest -PathType Leaf)) {
        return
    }
    $hManifest = Import-PowerShellDataFile -Path $sManifest
    $hManifest.PrivateData.HotlineTool.RequiredProjectModules | Where-Object { $_ } | ForEach-Object { [string]$_ }
}
