function Get-JavaScriptHideAutomation {
    <#
    .SYNOPSIS
        Returns a JavaScript snippet to hide browser automation indicators

    .DESCRIPTION
        Returns a JavaScript script that completely hides indicators that the
        browser is being controlled by Selenium (webdriver property, plugins,
        automation CSS elements, etc.).

    .OUTPUTS
        [string]. JavaScript code to execute in the browser.

    .EXAMPLE
        $script = Get-JavaScriptHideAutomation
        $driver.ExecuteScript($script)

    .NOTES
        Author  : Loïc Ade
        Version : 1.0.0
    #>
    
    return @'
Object.defineProperty(navigator, 'webdriver', {
    get: () => undefined,
});

Object.defineProperty(navigator, 'plugins', {
    get: () => [1, 2, 3, 4, 5],
});

Object.defineProperty(navigator, 'languages', {
    get: () => ['en-US', 'en', 'fr-FR', 'fr'],
});

window.chrome = {
    runtime: {},
};

Object.defineProperty(navigator, 'permissions', {
    get: () => ({
        query: () => Promise.resolve({state: 'granted'}),
    }),
});

// Hide automation elements via CSS
const style = document.createElement('style');
style.textContent = `
    .infobar, 
    [role="alert"],
    [data-test-id*="automation"],
    [data-automation*="true"],
    .automation-warning,
    .automation-infobar,
    .dev-tools-warning {
        display: none !important;
        visibility: hidden !important;
        height: 0 !important;
        overflow: hidden !important;
    }
`;

const head = document.head || document.getElementsByTagName('head')[0];
if (head) {
    head.appendChild(style);
}

// Observer to remove newly added automation elements
const observer = new MutationObserver((mutations) => {
    mutations.forEach((mutation) => {
        mutation.addedNodes.forEach((node) => {
            if (node.nodeType === 1 && node.className && (
                node.className.includes('infobar') ||
                node.className.includes('automation') ||
                node.getAttribute('role') === 'alert'
            )) {
                node.style.display = 'none';
                node.remove();
            }
        });
    });
});

observer.observe(document.documentElement, {
    childList: true,
    subtree: true
});
'@
}
