(function () {
    var box = document.getElementById("topicSearch");
    var empty = document.getElementById("noResults");
    if (!box) return;

    box.addEventListener("input", function () {
        var term = box.value.toLowerCase().trim();
        var cards = document.querySelectorAll(".topic-card[data-search]");
        var shown = 0;

        for (var i = 0; i < cards.length; i++) {
            var match = cards[i].getAttribute("data-search").indexOf(term) !== -1;
            cards[i].style.display = match ? "" : "none";
            if (match) shown++;
        }
        empty.style.display = (shown === 0) ? "block" : "none";
    });
})();
