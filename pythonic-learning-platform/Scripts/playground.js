(function () {
    var CDN = "https://cdn.jsdelivr.net/pyodide/v0.26.4/full/";

    var codeBox = document.getElementById("pyCode");
    var runBtn = document.getElementById("pyRun");
    var clearBtn = document.getElementById("pyClear");
    var output = document.getElementById("pyOutput");
    var statusEl = document.getElementById("pyStatus");
    if (!codeBox || !runBtn) return;

    var pyodidePromise = null;

    function setStatus(text) { statusEl.textContent = text; }

    function getPython() {
        if (pyodidePromise) return pyodidePromise;
        setStatus("Loading Python (first run only, please wait)...");
        pyodidePromise = new Promise(function (resolve, reject) {
            var script = document.createElement("script");
            script.src = CDN + "pyodide.js";
            script.onload = resolve;
            script.onerror = function () { reject(new Error("offline")); };
            document.head.appendChild(script);
        }).then(function () {
            return loadPyodide({ indexURL: CDN });
        });
        return pyodidePromise;
    }

    runBtn.addEventListener("click", function () {
        output.textContent = "";
        runBtn.disabled = true;

        getPython().then(function (py) {

            py.setStdout({ batched: function (text) { output.textContent += text + "\n"; } });
            py.setStderr({ batched: function (text) { output.textContent += text + "\n"; } });
            setStatus("Running...");
            return py.runPythonAsync(codeBox.value);
        }).then(function () {
            setStatus("Done.");
        }).catch(function (err) {
            if (err && err.message === "offline") {
                pyodidePromise = null;
                setStatus("Could not load the Python engine. Check your internet connection and try again.");
            } else {

                output.textContent += (err && err.message ? err.message : String(err));
                setStatus("Your code has an error. Read the message above and try again.");
            }
        }).then(function () {
            runBtn.disabled = false;
        });
    });

    clearBtn.addEventListener("click", function () {
        output.textContent = "";
        setStatus("");
    });

    var examples = document.querySelectorAll(".lesson pre");
    for (var i = 0; i < examples.length; i++) {
        (function (pre) {
            var btn = document.createElement("button");
            btn.type = "button";
            btn.className = "try-btn";
            btn.textContent = "Try it";
            btn.addEventListener("click", function () {
                codeBox.value = pre.textContent.replace(/\s+$/, "");
                document.getElementById("playground").scrollIntoView({ behavior: "smooth", block: "center" });
                codeBox.focus();
            });
            pre.parentNode.insertBefore(btn, pre);
        })(examples[i]);
    }
})();
