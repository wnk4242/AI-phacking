(function () {
  "use strict";

  var apiKeyScrollY = null;

  function apiKeyInput() {
    return document.getElementById("api_key_file");
  }

  function isApiKeyControl(target) {
    return target instanceof Element &&
      (target.id === "api_key_file" ||
        Boolean(target.closest(".api-key-menu .btn-file")));
  }

  function keepApiKeyInputOnButton() {
    var input = apiKeyInput();
    if (!input) return;

    var button = input.closest(".btn-file");
    if (button) button.style.overflow = "hidden";

    input.style.setProperty("top", "0", "important");
    input.style.setProperty("left", "0", "important");
    input.style.setProperty("width", "100%", "important");
    input.style.setProperty("height", "100%", "important");
    input.style.setProperty("opacity", "0", "important");
    input.style.setProperty("cursor", "pointer", "important");
  }

  function rememberApiKeyScroll(event) {
    if (isApiKeyControl(event.target)) apiKeyScrollY = window.scrollY;
  }

  function restoreApiKeyScroll() {
    if (apiKeyScrollY === null) return;

    var retainedY = apiKeyScrollY;
    window.scrollTo(0, retainedY);
    window.requestAnimationFrame(function () {
      window.scrollTo(0, retainedY);
    });
  }

  document.addEventListener("pointerdown", rememberApiKeyScroll, true);
  document.addEventListener("mousedown", rememberApiKeyScroll, true);
  document.addEventListener("focusin", function (event) {
    if (event.target === apiKeyInput()) restoreApiKeyScroll();
  }, true);
  document.addEventListener("change", function (event) {
    if (event.target === apiKeyInput()) restoreApiKeyScroll();
  }, true);
  window.addEventListener("focus", restoreApiKeyScroll);

  function initializeApiKeyControl() {
    keepApiKeyInputOnButton();
  }

  if (document.readyState === "loading") {
    document.addEventListener("DOMContentLoaded", initializeApiKeyControl);
  } else {
    initializeApiKeyControl();
  }
  document.addEventListener("shiny:connected", initializeApiKeyControl);
})();
