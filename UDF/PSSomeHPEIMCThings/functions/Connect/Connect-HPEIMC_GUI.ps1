function Connect-HPEIMC_GUI {
    <#
    .SYNOPSIS
        Connects to HPE IMC using a GUI credential dialog

    .DESCRIPTION
        Prompts the user for HPE IMC connection credentials via a GUI dialog
        (Get-ConnectionInfo), then establishes the API connection. Returns a
        DialogResultAction indicating whether the connection was validated or canceled.

    .OUTPUTS
        [DialogResultAction]. Validate with connection info, or Cancel if authentication was canceled.

    .EXAMPLE
        $result = Connect-HPEIMC_GUI

    .NOTES
        Author  : Loïc Ade
        Version : 1.0.0
    #>

    $hHPEIMC = Get-ConnectionInfo -Name "HPEIMC"
    if ($hHPEIMC) {
        Connect-ePOAPI @hHPEIMC -IgnoreSSLError -GlobalVar
        return New-DialogResultAction "Validate" -Value $hHPEIMC
    } else {
        Write-Host "Authentication canceled" -ForegroundColor Red
        return New-DialogResultAction "Cancel"
    }
}
