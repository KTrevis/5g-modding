"use strict";
const $ = id => document.getElementById(id);
const {english: bundled, languages} = JSON.parse($("data").textContent);
let english = bundled;
let lang = languages.fr ? "fr" : Object.keys(languages)[0];
const projects = {};
const batchSize = 40;
let matches = [];
let loaded = 0;
const observer = new IntersectionObserver(entries => {
  if (entries.some(entry => entry.isIntersecting)) appendRows();
}, {rootMargin: "0px 0px 600px"});
const dialog = document.querySelector("dialog");
const keyPattern = /^[a-zA-Z0-9._-]{1,63}$/;
const multiline = /[\0\r\n\v\f\x1c-\x1e\x85\u2028\u2029]/;

function element(tag, text, className) {
  const node = document.createElement(tag);
  node.textContent = text;
  if (className) node.className = className;
  return node;
}

function readCatalog(text) {
  const entries = Object.create(null);
  for (const [i, line] of text.split(/\r?\n/).entries()) {
    if (!line.trim() || line.trimStart().startsWith("#")) continue;
    const split = line.indexOf("=");
    const key = line.slice(0, split).trim();
    const value = line.slice(split + 1).trim();
    if (split < 1 || !keyPattern.test(key) || key in entries || multiline.test(value))
      throw Error("Invalid or duplicate key on line " + (i + 1));
    entries[key] = value;
  }
  if (!Object.keys(entries).length) throw Error("Empty catalog");
  return entries;
}

function readProject(text, code) {
  const data = JSON.parse(text);
  if (data?.version !== 1 || data.language !== code || !data.entries ||
      typeof data.entries !== "object" || Array.isArray(data.entries))
    throw Error("Expected a version 1 " + languages[code] + " project.");
  const entries = Object.create(null);
  for (const [key, row] of Object.entries(data.entries)) {
    if (!keyPattern.test(key) || typeof row?.source !== "string" ||
        typeof row.translation !== "string" || multiline.test(row.translation) || multiline.test(row.source))
      throw Error("Invalid project entry: " + key);
    if (row.translation.trim()) entries[key] = row;
  }
  return entries;
}

function issue(key, translation) {
  if (!translation.trim()) return "";
  if (multiline.test(translation)) return "Use literal \\n for intentional line breaks.";
  const native = key.startsWith("msg.");
  function tokens(text) {
    if (native) return (text.match(/\{[^}]*\}/g) || []).join(" ");
    return [...new Set(text.match(/\{\d+\}/g))].sort().join(" ");
  }
  const expected = tokens(english[key]);
  if (expected === tokens(translation)) return "";
  return expected ? "Keep " + expected + (native ? " in this order." : ".") : "Unexpected placeholders.";
}

function statusOf(key, code = lang) {
  const row = projects[code][key];
  if (!row?.translation.trim()) return "missing";
  if (row.source !== english[key]) return "review";
  return issue(key, row.translation) ? "invalid" : "done";
}

function count(code, status) {
  return Object.keys(english).filter(key => statusOf(key, code) === status).length;
}

function progress() {
  const total = Object.keys(english).length;
  $("progress").textContent = count(lang, "done") + " / " + total + " translated · " +
    count(lang, "review") + " to review";
}

function projectText(code, full) {
  const entries = {...projects[code]};
  if (full) {
    for (const [key, source] of Object.entries(english))
      if (!Object.hasOwn(entries, key)) entries[key] = {source, translation: ""};
  }
  return JSON.stringify({version: 1, language: code, entries}, null, full ? 2 : 0);
}

const storageKey = code => "kanto.translator.v1." + code;
function save() {
  try {
    localStorage.setItem(storageKey(lang), projectText(lang, false));
    $("saved").textContent = "Saved locally · Export JSON to keep a backup";
  } catch {
    $("saved").textContent = "Local save unavailable. Export JSON before closing.";
  }
}

function renderRow(key) {
  const row = element("div", "", "row");
  const left = element("div", "");
  left.append(element("div", english[key], "source"), element("small", key, "key"));
  const right = element("div", "");
  const field = document.createElement("textarea");
  field.rows = 1;
  field.placeholder = "Enter translation…";
  field.setAttribute("aria-label", key);
  field.lang = lang;
  field.value = projects[lang][key]?.translation ?? "";
  const warning = element("div", "");
  warning.setAttribute("role", "alert");
  function validate() {
    warning.textContent = issue(key, field.value);
    warning.className = warning.textContent ? "error" : "";
  }
  validate();
  const source = projects[lang][key]?.source ?? english[key];
  field.oninput = () => {
    const translation = field.value.replace(/\n/g, "\\n");
    if (field.value !== translation) field.value = translation;
    if (translation.trim()) projects[lang][key] = {source, translation};
    else delete projects[lang][key];
    validate();
    const button = right.querySelector("button");
    if (button) button.disabled = !translation.trim() || !!warning.textContent;
    progress();
    save();
  };

  right.append(field, warning);
  if (statusOf(key) === "review") {
    row.classList.add("changed");
    const previous = element("div", "Previously  ", "previous");
    previous.append(element("del", source));
    left.prepend(element("span", "English changed", "badge"), previous);
    const review = element("div", "", "review");
    const button = element("button", "Mark as reviewed");
    button.disabled = !!warning.textContent;
    button.onclick = () => {
      if (!projects[lang][key] || issue(key, field.value)) return;
      projects[lang][key].source = english[key];
      save();
      progress();
      if (matchesFilter(key)) {
        row.replaceWith(renderRow(key));
      } else {
        row.remove();
        matches.splice(matches.indexOf(key), 1);
        loaded--;
        updateResults();
      }
    };
    review.append(button);
    right.append(review);
  }
  row.append(left, right);
  return row;
}

function matchesFilter(key) {
  if ($("todo").checked && statusOf(key) === "done") return false;
  const query = $("search").value.trim().toLowerCase();
  return !query || [key, english[key], projects[lang][key]?.translation, projects[lang][key]?.source]
    .some(value => value?.toLowerCase().includes(query));
}

function updateResults() {
  $("results").textContent = matches.length + " results";
  if (!matches.length) $("rows").replaceChildren(element("div", "No matches", "row"));
}

function appendRows() {
  observer.disconnect();
  const batch = matches.slice(loaded, loaded + batchSize);
  $("rows").append(...batch.map(renderRow));
  loaded += batch.length;
  if (loaded < matches.length) observer.observe($("end"));
}

function render() {
  matches = Object.keys(english).filter(matchesFilter);
  loaded = 0;
  $("language").value = lang;
  $("rows").replaceChildren();
  appendRows();
  updateResults();
  progress();
  window.scrollTo(0, 0);
}

function download(name, text) {
  const link = document.createElement("a");
  link.download = name;
  link.href = URL.createObjectURL(new Blob([text], {type: "application/octet-stream"}));
  link.click();
  setTimeout(() => URL.revokeObjectURL(link.href), 30000);
}

function gameText(code) {
  const lines = [];
  for (const [key, source] of Object.entries(english)) {
    if (code === "en") lines.push(key + " = " + source);
    else if (statusOf(key, code) === "done")
      lines.push(key + " = " + projects[code][key].translation.trim());
  }
  return lines.length ? lines.join("\n") + "\n" : "";
}

async function importFile(file, code) {
  const text = new TextDecoder("utf-8", {fatal:true}).decode(await file.arrayBuffer());
  if (code === "en") {
    const next = readCatalog(text);
    if (!confirm("Use these " + Object.keys(next).length + " English entries for this session?")) return;
    english = next;
    $("notice").textContent = "Using " + file.name + " until reload. Reopen this file to restore this English version.";
  } else {
    let next;
    if (/\.json$/i.test(file.name)) {
      next = readProject(text, code);
    } else {
      const entries = readCatalog(text);
      next = Object.create(null);
      for (const [key, translation] of Object.entries(entries)) {
        if (!Object.hasOwn(english, key)) throw Error("Unknown key: " + key);
        if (translation) next[key] = {source: english[key], translation};
      }
      if (!confirm("TXT has no review history. Treat all imported translations as current?")) return;
    }
    if (Object.keys(projects[code]).length &&
        !confirm("Replace all local " + languages[code] + " translations? Export a backup first if needed.")) return;
    projects[code] = next;
    lang = code;
    save();
    const removed = Object.keys(next).filter(key => !Object.hasOwn(english, key)).length;
    $("notice").textContent = "Imported " + file.name + ". " +
      (removed ? removed + " obsolete entries kept in JSON only." : "");
  }
  $("todo").checked = false;
  $("search").value = "";
  render();
}

function option(label, detail, action) {
  const button = element("button", label);
  button.append(element("small", detail));
  button.onclick = action;
  $("options").append(button);
}

function choose(action) {
  document.querySelector("h2").textContent = action + " language";
  $("options").replaceChildren();
  $("hint").textContent = action === "Import" ? "English TXT or translation JSON / TXT" :
    "Choose a language, then a file format.";
  for (const [code, name] of Object.entries({en:"English", ...languages})) {
    const total = Object.keys(english).length;
    const detail = code === "en" ? "Source" : count(code, "missing") === total ? "Not started" :
      count(code, "done") + " / " + total;
    option(name, detail, () => {
      if (action === "Import") {
        dialog.close();
        const input = $("file");
        input.accept = code === "en" ? ".txt" : ".json,.txt";
        input.value = "";
        input.onchange = () => {
          if (input.files.length) importFile(input.files[0], code).catch(error => {
            $("notice").textContent = "Import failed: " + error.message;
          });
        };
        input.click();
      } else if (code === "en") {
        download("strings.txt", gameText(code));
        dialog.close();
      } else {
        document.querySelector("h2").textContent = "Export " + name;
        $("options").replaceChildren();
        option("Translation project", code + ".json", () => {
          download(code + ".json", projectText(code, true));
          dialog.close();
        });
        option("Game file", "strings." + code + ".txt", () => {
          download("strings." + code + ".txt", gameText(code));
          dialog.close();
        });
        $("hint").textContent = "JSON keeps all drafts and review history. Game file includes only " +
          count(code, "done") + " valid, reviewed translations out of " + total + ".";
        $("options").firstChild.focus();
      }
    });
  }
  dialog.showModal();
}

for (const [code, name] of Object.entries(languages)) {
  $("language").add(new Option(name, code));
  projects[code] = Object.create(null);
  try {
    const text = localStorage.getItem(storageKey(code));
    if (text) projects[code] = readProject(text, code);
  } catch {
    $("notice").textContent = "Local storage unavailable or unreadable. Keep JSON backups.";
  }
}
$("language").onchange = event => {
  lang = event.target.value;
  $("saved").textContent = "";
  render();
};
$("todo").onchange = $("search").oninput = () => render();
$("import").onclick = () => choose("Import");
$("export").onclick = () => choose("Export");
$("close").onclick = () => dialog.close();
render();
