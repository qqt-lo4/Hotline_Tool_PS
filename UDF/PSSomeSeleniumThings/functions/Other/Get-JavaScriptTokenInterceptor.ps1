function Get-JavaScriptTokenInterceptor {
    <#
    .SYNOPSIS
        Returns a JavaScript snippet to intercept Bearer tokens

    .DESCRIPTION
        Returns a JavaScript script that intercepts Bearer tokens from XMLHttpRequest
        and fetch API calls, checks localStorage/sessionStorage for stored tokens,
        and provides a function to trigger API requests for token capture.

    .OUTPUTS
        [string]. JavaScript code to execute in the browser.

    .EXAMPLE
        $script = Get-JavaScriptTokenInterceptor
        $driver.ExecuteScript($script)

    .NOTES
        Author  : Loïc Ade
        Version : 1.0.0
    #>
    
    return @'
(function() {
    window.capturedToken = null;
    window.tokenFound = false;
    window.allRequests = [];
    
    // Intercept XMLHttpRequest
    const originalXHRSetHeader = XMLHttpRequest.prototype.setRequestHeader;
    XMLHttpRequest.prototype.setRequestHeader = function(header, value) {
        if (header.toLowerCase() === 'authorization' && value.toLowerCase().startsWith('bearer ')) {
            window.capturedToken = value.substring(7);
            window.tokenFound = true;
            console.log('🎯 Token XHR capturé:', value.substring(0, 30) + '...');
        }
        return originalXHRSetHeader.apply(this, arguments);
    };
    
    const originalXHRSend = XMLHttpRequest.prototype.send;
    XMLHttpRequest.prototype.send = function(data) {
        window.allRequests.push({
            type: 'XHR',
            url: this._url || 'unknown',
            timestamp: new Date()
        });
        return originalXHRSend.apply(this, arguments);
    };
    
    // Intercept fetch
    const originalFetch = window.fetch;
    window.fetch = function(...args) {
        const [url, options] = args;
        
        window.allRequests.push({
            type: 'Fetch',
            url: url,
            timestamp: new Date()
        });
        
        if (options && options.headers) {
            // Handle different header types
            let headers = options.headers;
            if (headers instanceof Headers) {
                headers.forEach((value, key) => {
                    if (key.toLowerCase() === 'authorization' && value.toLowerCase().startsWith('bearer ')) {
                        window.capturedToken = value.substring(7);
                        window.tokenFound = true;
                        console.log('🎯 Token Fetch Headers capturé:', value.substring(0, 30) + '...');
                    }
                });
            } else if (typeof headers === 'object') {
                for (let key in headers) {
                    if (key.toLowerCase() === 'authorization') {
                        const auth = headers[key];
                        if (auth && auth.toLowerCase().startsWith('bearer ')) {
                            window.capturedToken = auth.substring(7);
                            window.tokenFound = true;
                            console.log('🎯 Token Fetch Object capturé:', auth.substring(0, 30) + '...');
                        }
                    }
                }
            }
        }
        return originalFetch.apply(this, arguments);
    };
    
    // Function to check storage
    window.checkStorage = function() {
        const keys = ['authToken', 'token', 'bearerToken', 'accessToken', 'access_token', 'jwt', 'jwtToken', 'varonis_token', 'api_token', 'Authorization'];
        
        // Check localStorage
        for (let key of keys) {
            let value = localStorage.getItem(key);
            if (value && value.length > 20) {
                window.capturedToken = value;
                window.tokenFound = true;
                console.log('🎯 Token localStorage capturé:', key);
                return value;
            }
        }
        
        // Check sessionStorage
        for (let key of keys) {
            let value = sessionStorage.getItem(key);
            if (value && value.length > 20) {
                window.capturedToken = value;
                window.tokenFound = true;
                console.log('🎯 Token sessionStorage capturé:', key);
                return value;
            }
        }
        
        // Check all localStorage and sessionStorage keys
        try {
            for (let i = 0; i < localStorage.length; i++) {
                const key = localStorage.key(i);
                const value = localStorage.getItem(key);
                if (value && value.match(/^[A-Za-z0-9\-\._~\+\/]+=*$/) && value.length > 50) {
                    window.capturedToken = value;
                    window.tokenFound = true;
                    console.log('🎯 Token localStorage trouvé:', key);
                    return value;
                }
            }
        } catch (e) {}
        
        return null;
    };
    
    // Function to trigger requests
    window.triggerRequests = function() {
        const urls = [
            '/api/user/profile', '/api/v1/me', '/api/status', '/user/profile',
            '/api/v1/users/me', '/api/auth/user', '/api/current-user',
            '/api/v1/authentication', '/api/session', '/api/v1/profile'
        ];
        urls.forEach((url, index) => {
            setTimeout(() => {
                fetch(url, {
                    method: 'GET',
                    headers: { 'Accept': 'application/json' },
                    credentials: 'include'
                }).catch(() => {});
            }, index * 200);
        });
    };
    
    return 'Interception configurée';
})();
'@
}
