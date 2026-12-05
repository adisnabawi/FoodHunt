// Nominatim's usage policy: max one search per second, no search-as-you-type.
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

    var pin = L.divIcon({
      className: "map-pin",
      html: '<span><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M20 10c0 6-8 12-8 12s-8-6-8-12a8 8 0 0 1 16 0Z"/><circle cx="12" cy="10" r="3"/></svg></span>',
      iconSize: [44, 44],
      iconAnchor: [22, 44],
      popupAnchor: [0, -40]
    });
    var marker = null;
    var lat = parseFloat(mapElement.dataset.lat);
    var lng = parseFloat(mapElement.dataset.lng);
    if (!isNaN(lat) && !isNaN(lng)) {
      map.setView([lat, lng], 17);
      var label = document.createElement("strong");
      label.textContent = mapElement.dataset.name || "";
      L.marker([lat, lng], { icon: pin }).addTo(map).bindPopup(label);
    }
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
        .then(function (response) {
          if (!response.ok) throw new Error("HTTP " + response.status);
          return response.json();
        })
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

                var content = document.createElement("div");
          var name = document.createElement("strong");
          name.textContent = place.name || query;
          content.appendChild(name);
          content.appendChild(document.createElement("br"));
          content.appendChild(document.createTextNode(place.display_name));

          if (marker) marker.remove();
          marker = L.marker(latLng, { icon: pin }).addTo(map).bindPopup(content).openPopup();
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
