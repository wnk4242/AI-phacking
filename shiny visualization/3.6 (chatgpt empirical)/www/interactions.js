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
    if (button) {
      button.style.overflow = "hidden";
      button.setAttribute("title", "");
    }

    input.setAttribute("title", "");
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

  function syncReplayDatasetTitle() {
    var summary = document.querySelector(".replay-dataset-summary[data-source-name]");
    if (!summary) return;

    var fullName = summary.getAttribute("data-source-name");
    if (!fullName) return;

    var select = document.getElementById("replay_dataset");
    var selectedItem = document.querySelector(
      "#replay_dataset + .selectize-control .selectize-input > .item"
    );
    if (select) select.setAttribute("title", fullName);
    if (selectedItem) selectedItem.setAttribute("title", fullName);
  }

  function initializeReplayDatasetTitle() {
    syncReplayDatasetTitle();
    if (!document.body || document.body.dataset.replayTitleObserver === "true") return;

    document.body.dataset.replayTitleObserver = "true";
    new MutationObserver(syncReplayDatasetTitle).observe(document.body, {
      childList: true,
      subtree: true
    });
  }

  if (document.readyState === "loading") {
    document.addEventListener("DOMContentLoaded", function () {
      initializeApiKeyControl();
      initializeReplayDatasetTitle();
    });
  } else {
    initializeApiKeyControl();
    initializeReplayDatasetTitle();
  }
  document.addEventListener("shiny:connected", function () {
    initializeApiKeyControl();
    initializeReplayDatasetTitle();
  });
})();
