const params = new URLSearchParams(location.hash.slice(1));
const statement = params.get("statement"), action = params.get("action");
const status = document.getElementById("status");
const download = document.getElementById("download"), live = document.getElementById("live");

function run() {
  if (!/^Lax\d+\..+$/u.test(statement) || !["live", "download"].includes(action)) {
    status.textContent = "Choose a proved statement from its declaration menu.";
    return;
  }
  document.getElementById("statement").textContent = statement;
  const worker = new Worker(new URL("./proof-worker.js", import.meta.url));
  worker.onerror = () => {
    status.textContent = "Could not assemble this proof. Reload the page to try again.";
    worker.terminate();
  };
  worker.onmessage = ({ data: { count, opening, error, url, file } }) => {
    if (count) {
      status.textContent = "Verified " + count + (count === 1 ? " Lean module…" : " Lean modules…");
      return;
    }
    if (opening) {
      status.textContent = "Preparing the proof for Live Lean…";
      return;
    }
    worker.terminate();
    if (error) {
      status.textContent = "Could not assemble this proof. " + error;
      return;
    }
    if (url) {
      location.replace(url);
      return;
    }
    download.download = statement.replace(/[^\p{L}\p{N}._'-]/gu, "_") + ".proof.lean";
    download.href = URL.createObjectURL(file);
    download.hidden = false;
    if (action === "live") {
      live.hidden = false;
      status.textContent = "This proof is too large for a Live Lean link. Open the downloaded file in the editor.";
    } else {
      status.textContent = "Your complete proof is ready. If the download did not start, use the link below.";
    }
    download.click();
  };
  worker.postMessage({ statement, editor: action === "live" ? live.href : null });
}

run();
