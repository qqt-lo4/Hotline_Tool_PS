function Show-ShortMessage {
    Param(
        [Parameter(Mandatory, Position = 0)]
        [string[]]$Message,
        [System.ConsoleColor]$MessageColor = (Get-CLIDialogTheme "ForegroundColor"),
        [System.ConsoleColor]$SeparatorColor = (Get-CLIDialogTheme "SeparatorColor"),
        [switch]$NoPause
    )
    Begin {
        Write-Separator -Char "-" -Length 40 -ForegroundColor $SeparatorColor
    }
    Process {
        foreach ($sMessage in $Message) {
            Write-Host $sMessage -ForegroundColor $MessageColor
        }
    }
    End {
        Write-Separator -Char "-" -Length 40 -ForegroundColor $SeparatorColor
        if (-not $NoPause) {
            Invoke-Pause -ReplaceByEmptyLine
        }
    }
}
