const params = new URLSearchParams(location.hash.slice(1));
const statement = params.get("statement"), action = params.get("action");
const attempt = params.get("attempt") || undefined;
const status = document.getElementById("status");
const download = document.getElementById("download");
const editor = "https://live.lean-lang.org/#project=mathlib-v4.33.0";

function offerManualPaste(file) {
  const copy = document.getElementById("copy");
  const feedback = document.getElementById("copy-status");
  // Supply a blank buffer so Live Lean doesn't load its example.
  document.getElementById("live").href = editor + "&code=%20";
  document.getElementById("manual").hidden = false;
  copy.onclick = async () => {
    try {
      if (navigator.clipboard?.write && window.ClipboardItem) {
        const text = file.slice(0, file.size, "text/plain");
        await navigator.clipboard.write([new ClipboardItem({ "text/plain": text })]);
      } else {
        await navigator.clipboard.writeText(await file.text());
      }
      feedback.textContent = "Proof copied. Paste it into Live Lean.";
    } catch {
      feedback.textContent = "Copy failed. You can download the Lean file and copy its contents.";
    }
  };
}

function fail(message) {
  status.textContent = "Could not assemble the proof.";
  const detail = document.getElementById("detail");
  detail.textContent = message;
  detail.hidden = false;
}

function run() {
  if (!/^Lax\d+\..+$/u.test(statement) || !["live", "download"].includes(action)) {
    status.textContent = "Choose a proof or attempt.";
    return;
  }
  const heading = attempt ? "Proof attempt" : "Complete proof";
  document.title = heading + " · Lax";
  document.querySelector("h1").textContent = heading;
  document.getElementById("statement").textContent = attempt ?? statement;
  if (attempt) {
    document.querySelector(".proof-note").textContent =
      "This attempt depends on open assumptions. The file lists them at the top and keeps them as axioms. Check the combined file in Lean.";
  }
  const worker = new Worker(new URL("./proof-worker.js?v=3", import.meta.url));
  worker.onerror = () => {
    fail("Reload the page to try again.");
    worker.terminate();
  };
  worker.onmessage = ({ data: { count, opening, error, url, file } }) => {
    if (count) {
      status.textContent = "Verified " + count + (count === 1 ? " Lean module…" : " Lean modules…");
      return;
    }
    if (opening) {
      status.textContent = "Preparing Live Lean…";
      return;
    }
    worker.terminate();
    if (error) {
      fail(error);
      return;
    }
    if (url) {
      location.replace(url);
      return;
    }
    download.download = (attempt ?? statement).replace(/[^\p{L}\p{N}._'-]/gu, "_") +
      (attempt ? ".attempt.lean" : ".proof.lean");
    download.href = URL.createObjectURL(file);
    download.hidden = false;
    if (action === "download") {
      status.textContent = attempt ? "Your proof attempt is ready." : "Your proof is ready.";
      download.click();
    } else {
      status.textContent = "Too large for a Live Lean link.";
      offerManualPaste(file);
    }
  };
  worker.postMessage({ statement, attempt, editor: action === "live" ? editor : null });
}

run();
