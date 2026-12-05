(function () {
  "use strict";

  function initHeader() {
    var header = document.querySelector("[data-site-header]");
    if (!header) return;
    var update = function () { header.classList.toggle("is-scrolled", window.scrollY > 8); };
    update();
    window.addEventListener("scroll", update, { passive: true });
  }

  function initNav() {
    var toggle = document.querySelector("[data-nav-toggle]");
    var nav = document.querySelector("[data-site-nav]");
    if (!toggle || !nav) return;
    var setOpen = function (open) {
      toggle.setAttribute("aria-expanded", String(open));
      nav.classList.toggle("is-open", open);
    };
    toggle.addEventListener("click", function () {
      setOpen(toggle.getAttribute("aria-expanded") !== "true");
    });
    document.addEventListener("keydown", function (event) {
      if (event.key === "Escape" && nav.classList.contains("is-open")) { setOpen(false); toggle.focus(); }
    });
  }

  function dismiss(toast) {
    toast.classList.add("is-leaving");
    toast.addEventListener("animationend", function () { toast.remove(); }, { once: true });
  }
  function initToasts() {
    document.querySelectorAll("[data-toast]").forEach(function (toast) {
      var close = toast.querySelector("[data-toast-close]");
      if (close) close.addEventListener("click", function () { dismiss(toast); });
      if (toast.getAttribute("role") === "status") setTimeout(function () { dismiss(toast); }, 6000);
    });
  }

  // Vanilla replacement for cocoon's jQuery plugin.
  function initNestedFields() {
    document.addEventListener("click", function (event) {
      var add = event.target.closest("a.add_fields");
      if (add) {
        event.preventDefault();
        var assoc = add.dataset.association;
        var assocs = add.dataset.associations;
        var template = add.dataset.associationInsertionTemplate;
        var id = String(Date.now()) + String(Math.floor(Math.random() * 1000));
        var html = template;
        [assoc, assocs].forEach(function (name) {
          html = html.replace(new RegExp("\\[new_" + name + "\\](.*?\\s)", "g"), "[" + id + "]$1")
                     .replace(new RegExp("_new_" + name + "_(\\w*)", "g"), "_" + id + "_$1");
        });
        var holder = document.createElement("template");
        holder.innerHTML = html.trim();
        var row = holder.content.firstElementChild;
        add.parentNode.parentNode.insertBefore(row, add.parentNode);
        var input = row.querySelector("input, textarea");
        if (input) input.focus();
        return;
      }

      var remove = event.target.closest("a.remove_fields");
      if (remove) {
        event.preventDefault();
        var wrapper = remove.closest(".nested-fields");
        if (!wrapper) return;
        if (remove.classList.contains("dynamic")) {
          wrapper.remove();
        } else {
          var destroy = wrapper.querySelector("input[type=hidden][name$='[_destroy]']");
          if (destroy) destroy.value = "1";
          wrapper.hidden = true;
        }
      }
    });

    document.addEventListener("keydown", function (event) {
      if (event.key !== " ") return;
      var link = event.target.closest && event.target.closest("a.add_fields, a.remove_fields");
      if (link) { event.preventDefault(); link.click(); }
    });
  }

  function initDropzones() {
    document.querySelectorAll("[data-dropzone]").forEach(function (zone) {
      var input = zone.querySelector("[data-dropzone-input]");
      var preview = zone.querySelector("[data-dropzone-preview]");
      if (!input || !preview) return;
      var url = null;
      input.addEventListener("change", function () {
        var file = input.files && input.files[0];
        if (!file || !/^image\/(jpeg|png|webp|gif)$/.test(file.type)) return;
        if (url) URL.revokeObjectURL(url);
        url = URL.createObjectURL(file);
        preview.src = url;
        preview.hidden = false;
      });
      ["dragenter", "dragover"].forEach(function (name) {
        zone.addEventListener(name, function () { zone.classList.add("is-dragging"); });
      });
      ["dragleave", "drop"].forEach(function (name) {
        zone.addEventListener(name, function () { zone.classList.remove("is-dragging"); });
      });
    });
  }

  // Sends the browser's location, if allowed, for the "verified" bonus.
  function initCheckIn() {
    document.querySelectorAll("[data-check-in]").forEach(function (form) {
      var sent = false;
      form.addEventListener("submit", function (event) {
        if (sent || form.dataset.located !== "true" || !navigator.geolocation) return;
        event.preventDefault();
        var button = form.querySelector("button[type=submit]");
        if (button) { button.disabled = true; button.lastChild.textContent = " Locating you…"; }
        var submit = function () { sent = true; form.submit(); };
        navigator.geolocation.getCurrentPosition(function (position) {
          form.querySelector("[data-lat]").value = position.coords.latitude.toFixed(6);
          form.querySelector("[data-lng]").value = position.coords.longitude.toFixed(6);
          submit();
        }, submit, { enableHighAccuracy: true, timeout: 8000, maximumAge: 60000 });
      });
    });
  }

  // "Near me" chip: asks for the browser's position and sends it rounded
  // to ~100 m. Hidden when the browser can't share a location.
  function initNearMe() {
    document.querySelectorAll("[data-near-me]").forEach(function (form) {
      if (!navigator.geolocation) return;
      form.hidden = false;
      var button = form.querySelector("button");
      var label = form.querySelector("[data-near-me-label]");
      var status = document.querySelector("[data-near-me-status]");
      var located = false;

      form.addEventListener("submit", function (event) {
        if (located) return;
        event.preventDefault();
        button.disabled = true;
        button.classList.add("is-loading");
        label.textContent = "Locating…";
        if (status) status.textContent = "";
        navigator.geolocation.getCurrentPosition(function (position) {
          form.querySelector("[data-near-me-lat]").value = position.coords.latitude.toFixed(3);
          form.querySelector("[data-near-me-lng]").value = position.coords.longitude.toFixed(3);
          located = true;
          form.submit();
        }, function (error) {
          button.disabled = false;
          button.classList.remove("is-loading");
          label.textContent = "Near me";
          if (status) {
            status.textContent = error.code === error.PERMISSION_DENIED
              ? "Location access is blocked. Allow it in your browser, or pick an area."
              : "Couldn't find your location. Try again, or pick an area.";
          }
        }, { timeout: 10000, maximumAge: 300000 });
      });
    });

    // Keep the selected chip visible in the scrolling row.
    document.querySelectorAll("[data-chips]").forEach(function (row) {
      var active = row.querySelector(".is-active");
      if (active && row.scrollWidth > row.clientWidth) {
        row.scrollLeft = active.offsetLeft - row.clientWidth / 2 + active.offsetWidth / 2;
      }
    });
  }

  // "Use my current location" on the restaurant form fills latitude/longitude.
  function initCoordsLocate() {
    document.querySelectorAll("[data-coords]").forEach(function (box) {
      var button = box.querySelector("[data-coords-locate]");
      var status = box.querySelector("[data-coords-status]");
      var lat = box.querySelector("input[name$='[latitude]']");
      var lng = box.querySelector("input[name$='[longitude]']");
      if (!button || !lat || !lng || !navigator.geolocation) return;
      button.hidden = false;

      button.addEventListener("click", function () {
        button.disabled = true;
        status.textContent = "Finding you…";
        navigator.geolocation.getCurrentPosition(function (position) {
          lat.value = position.coords.latitude.toFixed(6);
          lng.value = position.coords.longitude.toFixed(6);
          var accuracy = Math.round(position.coords.accuracy);
          status.textContent = "Filled in (accurate to about " + accuracy + " m). Check it's the restaurant, not where you are now.";
          button.disabled = false;
        }, function (error) {
          status.textContent = error.code === error.PERMISSION_DENIED
            ? "Location access is blocked. Allow it in your browser, or type the coordinates."
            : "Couldn't get your location. Try again, or type the coordinates.";
          button.disabled = false;
        }, { enableHighAccuracy: true, timeout: 10000, maximumAge: 0 });
      });
    });
  }

  function init() {
    initCoordsLocate();
    initNearMe();
    initCheckIn();
    initHeader();
    initNav();
    initToasts();
    initNestedFields();
    initDropzones();
  }

  if (document.readyState === "loading") {
    document.addEventListener("DOMContentLoaded", init);
  } else {
    init();
  }
})();
