function Read-SCCMInfo {
    <#
    .SYNOPSIS
        Prompts the user for SCCM server connection information

    .DESCRIPTION
        Interactively collects SCCM server address, port, and credentials from the user.
        Uses Read-ServerPortCred to handle the prompting logic. Supports reusing existing
        credentials from a previous connection.

    .PARAMETER SCCMAPI
        An existing SCCM API connection object. If provided, the user is offered to reuse its credentials.

    .PARAMETER DefaultValue
        A default value for the server address, shown in the prompt.

    .OUTPUTS
        [PSCustomObject]. Object containing Server, Port, and Credential information.

    .EXAMPLE
        $info = Read-SCCMInfo

    .EXAMPLE
        $info = Read-SCCMInfo -SCCMAPI $existingConnection -DefaultValue "sccm.contoso.com"

    .NOTES
        Author  : Loïc Ade
        Version : 1.0.0
    #>

    Param(
        [Parameter(Position = 0)]
        [AllowNull()]
        [object]$SCCMAPI,
        [string]$DefaultValue
    )
    Begin {
        $ServerHeaderQuestion = if ($DefaultValue) {
            "Please enter SCCM server info [$DefaultValue]"
        } else {
            "Please enter SCCM server info"
        }
        $PortHeaderQuestion = "Please enter SCCM server port number"
        $KeepCredMessage = "Credentials are already in the `$SCCMAPI variable. Do you want to keem them? (Server=%s)"
        $EnterCredQuestion = "Please enter SCCM credentials"
    }
    Process {
        return Read-ServerPortCred -ObjectAPI $SCCMAPI `
                                    -ServerHeaderQuestion $ServerHeaderQuestion `
                                    -PortHeaderQuestion $PortHeaderQuestion `
                                    -KeepCredMessage $KeepCredMessage `
                                    -EnterCredQuestion $EnterCredQuestion `
                                    -DefaultValue $DefaultValue
    }
}
