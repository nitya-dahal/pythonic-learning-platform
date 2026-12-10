(function () {
    var box = document.getElementById("quizBox");
    if (!box) return;

    var fill = document.getElementById("progressFill");
    var text = document.getElementById("progressText");
    var timerEl = document.getElementById("timerText");

    function updateProgress() {
        var radios = box.querySelectorAll("input[type=radio]");
        var groups = {};
        for (var i = 0; i < radios.length; i++) {
            if (!(radios[i].name in groups)) groups[radios[i].name] = false;
            if (radios[i].checked) groups[radios[i].name] = true;
        }
        var total = 0, answered = 0;
        for (var name in groups) {
            total++;
            if (groups[name]) answered++;
        }
        var percent = total === 0 ? 0 : Math.round(answered / total * 100);
        fill.style.width = percent + "%";
        text.textContent = answered + " of " + total + " answered";
    }
    box.addEventListener("change", updateProgress);
    updateProgress();

    var remaining = parseInt(box.getAttribute("data-seconds"), 10) || 300;

    function show() {
        var m = Math.floor(remaining / 60);
        var s = remaining % 60;
        timerEl.textContent = m + ":" + (s < 10 ? "0" : "") + s;
        if (remaining <= 30) timerEl.className = "timer-low";
    }
    show();

    var ticker = setInterval(function () {
        remaining--;
        show();
        if (remaining <= 0) {
            clearInterval(ticker);

            document.getElementById(box.getAttribute("data-timeup")).value = "1";
            document.getElementById(box.getAttribute("data-submit")).click();
        }
    }, 1000);

    document.getElementById(box.getAttribute("data-submit")).addEventListener("click", function () {
        clearInterval(ticker);
    });
})();
