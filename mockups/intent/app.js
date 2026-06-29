const prototype = document.querySelector(".prototype");
const screens = [...document.querySelectorAll("[data-screen]")];
const screenTargets = [...document.querySelectorAll("[data-screen-target]")];
const composerContext = document.querySelector("#composer-context");
const mobileScreenName = document.querySelector("#mobile-screen-name");
const pickerMenu = document.querySelector("#picker-menu");
const agentSheet = document.querySelector("#agent-sheet");
const intentForm = document.querySelector("#intent-form");
const intentInput = document.querySelector("#intent-input");
const toast = document.querySelector("#toast");
const toastTitle = document.querySelector("#toast-title");
const toastMessage = document.querySelector("#toast-message");
let toastTimer;

const labels = {
  brief: "Brief",
  decision: "Decision",
  mission: "Mission",
  draft: "Draft",
  recall: "Recall",
  mail: "Mail",
  privacy: "Privacy",
};

function setScreen(name) {
  const selected = screens.find((screen) => screen.dataset.screen === name);
  if (!selected) return;

  screens.forEach((screen) => screen.classList.toggle("is-active", screen === selected));
  screenTargets.forEach((target) => {
    target.classList.toggle("is-active", target.dataset.screenTarget === name && target.classList.contains("screen-tab"));
  });

  composerContext.textContent = labels[name];
  mobileScreenName.textContent = labels[name];
  pickerMenu.classList.remove("is-open");
  selected.scrollTop = 0;
  history.replaceState(null, "", `#${name}`);
  document.title = `${labels[name]} — Private Email Agent`;
}

function openAgentSheet() {
  agentSheet.classList.add("is-open");
  agentSheet.setAttribute("aria-hidden", "false");
  prototype.classList.add("has-sheet");
}

function closeAgentSheet() {
  agentSheet.classList.remove("is-open");
  agentSheet.setAttribute("aria-hidden", "true");
  prototype.classList.remove("has-sheet");
}

function showToast(title, message) {
  clearTimeout(toastTimer);
  toastTitle.textContent = title;
  toastMessage.textContent = message;
  toast.classList.add("is-visible");
  toastTimer = setTimeout(() => toast.classList.remove("is-visible"), 4200);
}

function processIntent(value) {
  const intent = value.trim();
  if (!intent) return;
  const normalized = intent.toLowerCase();

  if (normalized.includes("need") || normalized.includes("decision")) {
    setScreen("decision");
  } else if (normalized.includes("reply") || normalized.includes("draft")) {
    setScreen("draft");
  } else if (normalized.includes("mission") || normalized.includes("waiting")) {
    setScreen("mission");
  } else if (normalized.includes("find") || normalized.includes("search") || normalized.includes("proposal")) {
    setScreen("recall");
  } else if (normalized.includes("inbox") || normalized.includes("mail")) {
    setScreen("mail");
  } else if (normalized.includes("privacy") || normalized.includes("claude") || normalized.includes("local")) {
    setScreen("privacy");
  } else {
    showToast("Intent understood", `“${intent}” would be handled in the current context.`);
  }

  intentInput.value = "";
}

document.addEventListener("click", (event) => {
  const target = event.target.closest("[data-screen-target]");
  if (target) {
    setScreen(target.dataset.screenTarget);
    return;
  }

  const actionTarget = event.target.closest("[data-action]");
  if (!actionTarget) return;
  const action = actionTarget.dataset.action;

  const actions = {
    "toggle-theme": () => {
      const next = document.documentElement.dataset.theme === "dark" ? "light" : "dark";
      document.documentElement.dataset.theme = next;
      localStorage.setItem("intent-theme", next);
    },
    "open-agent": openAgentSheet,
    "close-sheet": closeAgentSheet,
    "open-picker": () => pickerMenu.classList.toggle("is-open"),
    voice: () => {
      actionTarget.classList.toggle("is-listening");
      showToast(
        actionTarget.classList.contains("is-listening") ? "Listening" : "Voice stopped",
        actionTarget.classList.contains("is-listening")
          ? "Speak an intent. Consequential actions will still require confirmation."
          : "No action was taken.",
      );
    },
    "approve-decision": () =>
      showToast("Decision approved", "The reply accepting 2 July is ready to send."),
    "send-draft": () => showToast("Reply sent", "The Mission is now waiting for the collection date."),
    "follow-up": () =>
      showToast("Follow-up prepared", "It will send after your approval."),
    "show-waiting": () => setScreen("brief"),
    "handle-today": () =>
      showToast("Today is handled", "18 routine messages processed. Two decisions still need you."),
    "pause-agent": () => {
      closeAgentSheet();
      showToast("Agent paused", "Search, summaries, and manual drafting remain available.");
    },
    "hide-toast": () => toast.classList.remove("is-visible"),
  };

  actions[action]?.();
});

document.addEventListener("click", (event) => {
  const option = event.target.closest(".decision-option");
  if (option) {
    document.querySelectorAll(".decision-option").forEach((item) => {
      item.classList.toggle("is-selected", item === option);
    });
  }

  const toggle = event.target.closest(".toggle");
  if (toggle) toggle.classList.toggle("is-on");

  const segment = event.target.closest(".segmented button");
  if (segment) {
    segment.parentElement.querySelectorAll("button").forEach((button) => {
      button.classList.toggle("is-active", button === segment);
    });
  }
});

intentForm.addEventListener("submit", (event) => {
  event.preventDefault();
  processIntent(intentInput.value);
});

document.addEventListener("keydown", (event) => {
  if ((event.metaKey || event.ctrlKey) && event.key.toLowerCase() === "k") {
    event.preventDefault();
    setScreen("recall");
  }
  if (event.key === "Escape") {
    closeAgentSheet();
    pickerMenu.classList.remove("is-open");
  }
});

const savedTheme = localStorage.getItem("intent-theme");
if (savedTheme) document.documentElement.dataset.theme = savedTheme;

const initialScreen = location.hash.replace("#", "");
setScreen(labels[initialScreen] ? initialScreen : "brief");
