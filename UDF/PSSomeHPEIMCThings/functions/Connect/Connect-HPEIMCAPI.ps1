function Connect-HPEIMCAPI {
    <#
    .SYNOPSIS
        Connects to the HPE IMC REST API

    .DESCRIPTION
        Creates a connection object for the HPE IMC REST API with script methods
        for making GET and general API calls. Supports authentication via
        username/password or PSCredential. The returned object includes CallAPIGet
        and CallAPI methods for subsequent API requests.

    .PARAMETER Address
        The HPE IMC server address (hostname or IP).

    .PARAMETER Port
        The port number for the IMC API.

    .PARAMETER Username
        Username for authentication (used with Password).

    .PARAMETER Password
        SecureString password for authentication (used with Username).

    .PARAMETER Credential
        PSCredential object for authentication (alternative to Username/Password).

    .PARAMETER ignoreSSLError
        Ignore SSL certificate errors when connecting.

    .PARAMETER GlobalVar
        Store the connection object in the global variable $HPEIMCAPI.

    .OUTPUTS
        [OrderedDictionary]. Connection object with CallAPIGet and CallAPI script methods.

    .EXAMPLE
        $imc = Connect-HPEIMCAPI -Address "imc.domain.com" -Port 8443 -Credential $cred -ignoreSSLError

    .EXAMPLE
        Connect-HPEIMCAPI -Address "imc.domain.com" -Port 8443 -Username "admin" -Password $secPass -GlobalVar

    .NOTES
        Author  : Loïc Ade
        Version : 1.0.0
    #>

    Param(
        [Parameter(Position = 0)]
        [Alias("Server")]
        [string]$Address,
        [Parameter(Position = 1)]
        [int]$Port,
        [Parameter(Position = 2, ParameterSetName = "userpassword")]
        [string]$Username,
        [Parameter(Position = 3, ParameterSetName = "userpassword")]
        [securestring]$Password,
        [Parameter(Position = 2, ParameterSetName = "credential")]
        [pscredential]$Credential,
        [switch]$ignoreSSLError,
        [switch]$GlobalVar
    )

    $sUsername = if ($Username) { $Username } else { $Credential.UserName }
    $ssPassword = if ($Password) { $Password } else { $Credential.Password }
    $oResult = [ordered]@{
        Address = $Address
        Port = $Port
        Username = $sUsername
        Password = $ssPassword
        Credential = New-Object System.Management.Automation.PSCredential($sUsername,$ssPassword)
        BaseURL = "https://$Address`:$Port/imcrs/"
        IgnoreSSLError = $ignoreSSLError.IsPresent
        LatestTask = ""
    }

    $oResult | Add-Member -MemberType ScriptMethod -Name "IgnoreSSL" -Value {
        if ($this.IgnoreSSLError) {
            Invoke-IgnoreSSL
        }
    }
    
    $oResult | Add-Member -MemberType ScriptMethod -Name "CallAPIGet" -Value {
        Param([string]$url,[hashtable]$arguments,[bool]$Verbose = $false)
        $this.IgnoreSSL()
        $headers = @{
            #"Content-Type" = "application/json"
            "Accept" = "application/json"
        }
        
        $sUrl = if ($url -like "*://*") {
            $url
        } else {
            $this.BaseURL + $url
        }

        $hNewArgs = @{}
        foreach ($key in $arguments.Keys) {
            if ($url -like "*{$key}*") {
                $sUrl = $sUrl -replace "{$key}", $arguments[$key]
            } else {
                $hNewArgs.$key = $arguments[$key]
            }
        }

        if ($hNewArgs.Keys.Count -gt 0) {
            $sURL = $sUrl + "?" + (Convert-HashtableToURLArguments -Arguments $hNewArgs)
        }

        $iwrArgs = @{
            Headers = $headers
            Uri = $sUrl
            Method = "Get"
            Credential = $this.Credential
            UseBasicParsing = $true
        }

        $oAPICall = try {
            Invoke-WebRequest @iwrArgs
        } catch [System.Net.WebException] {
            $_.Exception.Response
        }
        $sStatus = if (($oAPICall.StatusCode -ge 200) -and ($oAPICall.StatusCode -le 299)) { "OK" } else { "Error" }
        $oResult = $oAPICall.Content | ConvertFrom-Json | ConvertTo-Hashtable
        if ($Verbose -or ($sStatus -eq "Error")) {
            $hResult = [ordered]@{
                http = $oAPICall
                json = $oResult
                status = $sStatus
                url = $sUrl
                body = $sbody
            }
            return $hResult    
        } else {
            $oResult
        }
    }

    $oResult | Add-Member -MemberType ScriptMethod -Name "CallAPI" -Value {
        Param([string]$url,[Microsoft.PowerShell.Commands.WebRequestMethod]$method = "Get",[hashtable]$arguments,[object]$body,[bool]$Verbose = $false)
        $this.IgnoreSSL()
        $headers = @{
            "Content-Type" = "application/json"
            "Accept" = "application/json"
        }
        $sBody = if ($body) {
            if ($body -is [string]) {
                $body
            } else{
                $body | ConvertTo-Hashtable | ConvertTo-Json
            }
        } else {
            "{}"
        }

        #$sBody | Out-Host
        $sUrl = if ($url -like "*://*") {
            $url
        } else {
            $this.BaseURL + $url
        }

        $hNewArgs = @{}
        foreach ($key in $arguments.Keys) {
            if ($url -like "*{$key}*") {
                $sUrl = $sUrl -replace "{$key}", $arguments[$key]
            } else {
                $hNewArgs.$key = $arguments[$key]
            }
        }

        if ($hNewArgs.Keys.Count -gt 0) {
            $sURL = $sUrl + "?" + (Convert-HashtableToURLArguments -Arguments $hNewArgs)
        }

        $iwrArgs = @{
            Headers = $headers
            Uri = $sUrl
            Method = $method
            Credential = $this.Credential
        }
        if ($method -in @("Post", "Put")) {
            $iwrArgs.Body = $sBody
        }

        $oAPICall = try {
            Invoke-WebRequest @iwrArgs
        } catch [System.Net.WebException] {
            $_.Exception.Response
        }
        $sStatus = if (($oAPICall.StatusCode -ge 200) -and ($oAPICall.StatusCode -le 299)) { "OK" } else { "Error" }
        $oResult = if ($oAPICall.Content) {$oAPICall.Content | ConvertFrom-Json }
        if ($Verbose -or ($sStatus -eq "Error")) {
            $hResult = [ordered]@{
                http = $oAPICall
                json = $oResult
                status = $sStatus
                url = $sUrl
                body = $sbody
            }
            return $hResult    
        } else {
            $oResult
        }
    }

    if ($GlobalVar.IsPresent) {
        $Global:HPEIMCAPI = $oResult
    } else {
        return $oResult
    }
}