function Connect-SCCMAPI {
    <#
    .SYNOPSIS
        Connects to the SCCM AdminService API and returns a session object

    .DESCRIPTION
        Authenticates to an SCCM (ConfigMgr) server's AdminService WMI endpoint
        using username/password or PSCredential. Returns a connection object with
        a CallAPI() method for querying WMI classes with optional OData filters.

    .PARAMETER Server
        The SCCM server hostname or IP address.

    .PARAMETER Port
        The port number for the AdminService endpoint.

    .PARAMETER Username
        The username for authentication (used with Password parameter set).

    .PARAMETER Password
        The password as SecureString (used with Username parameter set).

    .PARAMETER Credential
        A PSCredential object for authentication (alternative to Username/Password).

    .PARAMETER IgnoreSSLError
        If specified, ignores SSL certificate validation errors.

    .PARAMETER GlobalVar
        If specified, stores the connection object in $Global:SCCMAPI instead of returning it.

    .OUTPUTS
        [PSCustomObject]. Connection object with Server, BaseURL, Credential, API, and CallAPI() method.

    .EXAMPLE
        $sccm = Connect-SCCMAPI -Server "sccm.contoso.com" -Port 443 -Credential (Get-Credential)

    .EXAMPLE
        Connect-SCCMAPI -Server "sccm.contoso.com" -Port 443 -Username "admin" -Password $securePass -GlobalVar

    .NOTES
        Author  : Loïc Ade
        Version : 1.0.0
    #>

    Param(
        [Parameter(Mandatory)]
        [string]$Server,
        [int]$Port,
        [Parameter(Mandatory, ParameterSetName = "UserPasswd")]
        [string]$Username,
        [Parameter(Mandatory, ParameterSetName = "UserPasswd")]
        [securestring]$Password,
        [Parameter(Mandatory, ParameterSetName = "Credential")]
        [pscredential]$Credential,
        [switch]$IgnoreSSLError,
        [switch]$GlobalVar
    )
    Begin {
        $sURL = "https://$server`:$Port/AdminService/wmi/"
        $oCredential = if ($Credential) {
            $Credential
        } else {
            New-Object System.Management.Automation.PSCredential($Username,$Password)
        }

        # Ignore SSL errors
        if ($IgnoreSSLError.IsPresent) {
            Invoke-IgnoreSSL
        }
    }
    Process {
        # Probe the AdminService root once to validate credentials +
        # produce the service metadata. The actual data queries go
        # through Invoke-SCCMRestMethod, which holds every line of
        # the HTTP / URL / parse logic. The connection object below
        # is intentionally a pure data carrier (no script methods).
        $iwr = Invoke-WebRequest -Uri $sURL -Credential $oCredential -UseBasicParsing
        if ($null -ne $iwr) {
            $oResult = [PSCustomObject]@{
                Server         = $Server
                Port           = $Port
                BaseURL        = $sURL
                User           = $Username
                Password       = $Password
                Credential     = $oCredential
                IgnoreSSLError = $IgnoreSSLError.IsPresent
                WebRequest     = $iwr
                API            = $iwr.Content | ConvertFrom-Json
            }
            if ($GlobalVar.IsPresent) {
                $Global:SCCMAPI = $oResult
            } else {
                return $oResult
            }
        }
    }
}
