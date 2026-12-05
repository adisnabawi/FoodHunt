// OpenStreetMap place search on the restaurant page (Leaflet + Nominatim).
// Free, no API key. Nominatim's usage policy allows at most one search per
// second and no search-as-you-type, so we only search when the form is submitted.
(function () {
  function init() {
    var mapElement = document.getElementById("map");
    var form = document.getElementById("map-search");
    if (!mapElement || !form || !window.L) return;

    var map = L.map(mapElement).setView([2.997507, 101.649392], 13); // Seri Kembangan
    L.tileLayer("https://tile.openstreetmap.org/{z}/{x}/{y}.png", {
      maxZoom: 19,
      attribution: '&copy; <a href="https://www.openstreetmap.org/copyright">OpenStreetMap</a> contributors'
    }).addTo(map);

    var marker = null;
    var input = document.getElementById("map-search-input");
    var button = form.querySelector("button");
    var status = document.getElementById("map-search-status");
    var lastSearch = 0;

    form.addEventListener("submit", function (event) {
      event.preventDefault();
      var query = input.value.trim();
      if (!query || Date.now() - lastSearch < 1000) return;
      lastSearch = Date.now();
      button.disabled = true;
      status.textContent = "Searching…";

      var url = "https://nominatim.openstreetmap.org/search?format=jsonv2&limit=1&q=" + encodeURIComponent(query);
      fetch(url, { headers: { "Accept-Language": document.documentElement.lang || "en" } })
        .then(function (response) { return response.json(); })
        .then(function (results) {
          if (!results.length) {
            status.textContent = "No place found for “" + query + "”.";
            return;
          }
          var place = results[0];
          var latLng = [parseFloat(place.lat), parseFloat(place.lon)];
          if (place.boundingbox) {
            var b = place.boundingbox.map(parseFloat);
            map.fitBounds([[b[0], b[2]], [b[1], b[3]]], { maxZoom: 17 });
          } else {
            map.setView(latLng, 17);
          }

          // Build the popup with text nodes so place names can't inject HTML.
          var content = document.createElement("div");
          var name = document.createElement("strong");
          name.textContent = place.name || query;
          content.appendChild(name);
          content.appendChild(document.createElement("br"));
          content.appendChild(document.createTextNode(place.display_name));

          if (marker) marker.remove();
          marker = L.marker(latLng).addTo(map).bindPopup(content).openPopup();
          status.textContent = "";
        })
        .catch(function () {
          status.textContent = "Search failed. Please try again.";
        })
        .finally(function () {
          button.disabled = false;
        });
    });
  }

  if (document.readyState === "loading") {
    document.addEventListener("DOMContentLoaded", init);
  } else {
    init();
  }
})();
