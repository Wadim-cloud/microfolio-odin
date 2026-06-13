/**
 * Portfolio Visitor Logger
 * ─────────────────────────
 * Immediately sends a POST request with page view metadata to n8n.
 * No local storage state, no email triggers on client side.
 */
(function () {
    var WEBHOOK = 'https://dev.wadiem.cloudns.be/n8n-webhook/webhook/visitorlog1234/webhook/log-visit';

    // Collect metadata
    var data = {
        page: location.pathname || '/',
        referrer: document.referrer || 'direct',
        viewport: window.innerWidth + 'x' + window.innerHeight,
        user_agent: navigator.userAgent
    };

    var body = JSON.stringify(data);

    try {
        if (navigator.sendBeacon) {
            navigator.sendBeacon(WEBHOOK, new Blob([body], { type: 'application/json' }));
        } else if (window.fetch) {
            fetch(WEBHOOK, {
                method: 'POST',
                headers: { 'Content-Type': 'application/json' },
                body: body,
                keepalive: true
            }).catch(function() {});
        } else {
            var xhr = new XMLHttpRequest();
            xhr.open('POST', WEBHOOK, true);
            xhr.setRequestHeader('Content-Type', 'application/json');
            xhr.send(body);
        }
    } catch (e) {
        // Silent catch to prevent console noise for visitors
    }
})();
