(function () {
    var root = document.documentElement;

    function currentTheme() {
        return root.getAttribute("data-theme") === "dark" ? "dark" : "light";
    }

    var themeBtn = document.getElementById("themeToggle");
    if (themeBtn) {
        function refresh() {
            var dark = currentTheme() === "dark";
            themeBtn.setAttribute("aria-label", dark ? "Switch to light mode" : "Switch to dark mode");
            themeBtn.setAttribute("title", dark ? "Switch to light mode" : "Switch to dark mode");
        }
        refresh();
        themeBtn.addEventListener("click", function () {
            var next = currentTheme() === "dark" ? "light" : "dark";
            root.setAttribute("data-theme", next);
            try { localStorage.setItem("pyTheme", next); } catch (e) { }
            refresh();
            if (document.querySelector("canvas")) { location.reload(); }
        });
    }

    var EYE_ON = '<svg class="eye-on" viewBox="0 0 24 24" aria-hidden="true"><path d="M12 5C7 5 2.7 8.1 1 12.5 2.7 16.9 7 20 12 20s9.3-3.1 11-7.5C21.3 8.1 17 5 12 5zm0 12.5a5 5 0 1 1 0-10 5 5 0 0 1 0 10zm0-8a3 3 0 1 0 0 6 3 3 0 0 0 0-6z"/></svg>';
    var EYE_OFF = '<svg class="eye-off" viewBox="0 0 24 24" aria-hidden="true"><path d="M2.8 2.8 1.4 4.2l3.2 3.2C3.1 8.7 1.8 10.4 1 12.5 2.7 16.9 7 20 12 20c1.8 0 3.5-.4 5-1.1l2.8 2.8 1.4-1.4L2.8 2.8zM12 17.5a5 5 0 0 1-4.6-7L9 12.1a3 3 0 0 0 3 3l1.5 1.5c-.5.6-1 .9-1.5.9zM12 5c-1 0-2 .2-2.9.5l2 2A5 5 0 0 1 17 12.5c0 .6-.1 1.1-.3 1.6l3 3c1.4-1.2 2.5-2.7 3.3-4.6C21.3 8.1 17 5 12 5z"/></svg>';

    function addEye(input) {
        var wrap = document.createElement("span");
        wrap.className = "pw-wrap";
        input.parentNode.insertBefore(wrap, input);
        wrap.appendChild(input);

        var btn = document.createElement("button");
        btn.type = "button";
        btn.className = "pw-eye";
        btn.setAttribute("aria-label", "Show password");
        btn.setAttribute("aria-pressed", "false");
        btn.innerHTML = EYE_ON + EYE_OFF;
        btn.addEventListener("click", function () {
            var show = input.type === "password";
            input.type = show ? "text" : "password";
            btn.setAttribute("aria-pressed", show ? "true" : "false");
            btn.setAttribute("aria-label", show ? "Hide password" : "Show password");
        });
        wrap.appendChild(btn);
        return wrap;
    }

    function score(p) {
        if (!p) return 0;
        var points = 0;
        if (p.length >= 8) points++;
        if (p.length >= 12) points++;
        if (/[a-z]/.test(p) && /[A-Z]/.test(p)) points++;
        if (/\d/.test(p)) points++;
        if (/[^A-Za-z0-9]/.test(p)) points++;
        if (p.length < 8) return 1;
        if (!/[A-Za-z]/.test(p) || !/\d/.test(p)) return Math.min(points, 2);
        if (points <= 2) return 2;
        if (points === 3) return 3;
        return 4;
    }

    var LABELS = ["", "Weak", "Fair", "Good", "Strong"];
    var HINTS = [
        "Use at least 8 characters with letters and numbers.",
        "Too short or too simple. Add more characters, letters and numbers.",
        "Okay, but longer is better. Try capital letters or a symbol.",
        "Good password.",
        "Strong password."
    ];

    function addMeter(input, wrap) {
        var meter = document.createElement("div");
        meter.className = "pw-meter";
        meter.setAttribute("data-level", "0");
        meter.innerHTML = '<div class="pw-bar"><span></span></div><small aria-live="polite">' + HINTS[0] + '</small>';
        wrap.parentNode.insertBefore(meter, wrap.nextSibling);
        var text = meter.querySelector("small");
        input.addEventListener("input", function () {
            var level = score(input.value);
            meter.setAttribute("data-level", String(level));
            text.textContent = level === 0 ? HINTS[0] : LABELS[level] + ": " + HINTS[level];
        });
    }

    var fields = Array.prototype.slice.call(document.querySelectorAll('input[type="password"]'));
    var wraps = fields.map(addEye);
    fields.forEach(function (input, i) {
        var next = fields[i + 1];
        if (next && /confirm/i.test(next.id)) { addMeter(input, wraps[i]); }
    });
})();
