// Keep lexing large source trees and compressing editor links off the UI thread.
importScripts("./lz-string.js");
self.onmessage = async ({ data: { statement, editor, attempt } }) => {
  try {
    const { assembleProof } = await import("./proof-source.js?v=3");
    const source = await assembleProof(statement, count => self.postMessage({ count }), attempt);
    if (editor) {
      self.postMessage({ opening: true });
      const url = new URL(editor);
      const hash = new URLSearchParams(url.hash.slice(1));
      // Live Lean decodes codez into normal, editable source on arrival.
      if (source.length < 50000) hash.set("code", source);
      else hash.set("codez", LZString.compressToBase64(source).replace(/=+$/, ""));
      // Live Lean uses decodeURIComponent, which treats '+' as a literal.
      url.hash = hash.toString().replaceAll("+", "%20");
      if (url.href.length < 1950000) {
        self.postMessage({ url: url.href });
        return;
      }
    }
    self.postMessage({ file: new Blob([source], { type: "text/plain;charset=utf-8" }) });
  } catch (error) {
    self.postMessage({ error: error.message });
  }
};
