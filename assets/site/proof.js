import { assembleProof } from "./proof-source.js";

const params = new URLSearchParams(location.hash.slice(1));
const statement = params.get("statement"), action = params.get("action");
const status = document.getElementById("status");
const download = document.getElementById("download"), live = document.getElementById("live");

async function run() {
  if (!/^Lax\d+\..+$/u.test(statement) || !["live", "download"].includes(action))
    throw new Error("Choose a proved statement from its declaration menu.");
  document.getElementById("statement").textContent = statement;
  const source = await assembleProof(statement, n => {
    status.textContent = "Verified " + n + (n === 1 ? " Lean module…" : " Lean modules…");
  });
  download.download = statement.replace(/[^\p{L}\p{N}._'-]/gu, "_") + ".proof.lean";
  download.href = URL.createObjectURL(new Blob([source], { type: "text/plain;charset=utf-8" }));
  download.hidden = false;
  if (action === "live") {
    status.textContent = "Opening the proof in Live Lean…";
    const editor = new URL(live.href);
    const hash = new URLSearchParams(editor.hash.slice(1));
    // Live Lean decodes codez into normal, editable source on arrival.
    if (source.length < 50000) hash.set("code", source);
    else hash.set("codez", LZString.compressToBase64(source).replace(/=+$/, ""));
    // Live Lean uses decodeURIComponent, which treats '+' as a literal.
    editor.hash = hash.toString().replaceAll("+", "%20");
    if (editor.href.length < 1950000) {
      location.replace(editor.href);
      return;
    }
    live.hidden = false;
    status.textContent = "This proof is too large for a Live Lean link. Open the downloaded file in the editor.";
  } else {
    status.textContent = "Your complete proof is ready. If the download did not start, use the link below.";
  }
  download.click();
}

run().catch(error => {
  status.textContent = "Could not assemble this proof. " + error.message;
});
