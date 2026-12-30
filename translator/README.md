# Kanto translator

Run `python3 translator/translate.py` from the repository root with Python 3.10+
and a terminal with curses. Use ↑ / ↓ or J / K, Enter to build, Q to cancel.
The build reads the Kanto catalog through its own validator. It does not write
to the mod. No ROM, server or package installation is needed for the editor.

Send **dist/index.html** to the translator. It contains the current English
catalog and opens offline. Include the selected language JSON if a translation
already exists. All four target languages are available even without a file.

## Translate

1. Open the HTML in a browser. Choose the target language in the second column.
   To resume, use **Import → language** and select the project JSON. Import
   replaces that language's local draft after confirmation.
2. Filter by **To do** for missing, changed or invalid translations. Search
   by key or text. Keep literal `\n` breaks, numbered arguments and native
   control codes. The editor converts typed line breaks to literal `\n`.
3. Compare **Previously** with the current English and select **Mark as
   reviewed** when the translation fits. Editing alone does not confirm a review.
4. Use **Export → language → Translation project** to keep a portable JSON
   backup. Browser storage for local files can be unavailable or specific to
   the HTML path. Keep a backup before moving or replacing the page.
5. Use **Export → language → Game file** for a UTF-8 Kanto catalog. Only
   valid, reviewed translations are included. Missing lines fall back to English.

For an English update, open a newly built HTML and import the previous JSON.
Alternatively, **Import → English** loads a complete replacement `strings.txt`
for this session only. The project keeps the last reviewed English per key.
Removed keys stay in the browser's JSON backup but never enter the game file.
A translated TXT alone has no history. Import it only if its English version
matches the current catalog.

## Scripted builds

```sh
python3 translator/translate.py --lang html
python3 translator/translate.py --lang all
python3 translator/translate.py --lang fr --out /tmp/translation
python3 translator/translate.py --lang fr --previous /tmp/translation/fr.json --out /tmp/update
```

The default output is `translator/dist/`. HTML is regenerated on each build.
Use `--force` to replace existing JSON outputs. A fresh project uses
`mods/kanto/strings.<lang>.txt` if present and assumes it matches the current
English. With `--previous`, previous entries take priority over the catalog,
including blank translations. The CLI emits only current keys. Keep the original
project if you need removed entries.

## Integrate

Review the exported TXT before replacing a mod catalog. For French, place it
at `mods/kanto/strings.fr.txt`, then run the following from the repository root.

```sh
python3 mods/kanto/tools/localize.py --export fr
python3 mods/kanto/tools/localize.py
```

Include the generated language-specific message banks with the catalog.
See [Kanto localization](../mods/kanto/LOCALIZATION.md) for field limits
and in-game checks. This editor covers the Kanto strings catalog only.

## Tests

Run `python3 translator/test_translate.py` for the Python tests.
For the full suite, install Node.js 20+ and npm, then run these commands.

```sh
cd translator
npm ci
npx playwright install chromium
npm test
```

The test builds the English catalog and opens it offline. Set `CHROMIUM`
to an existing browser executable to skip the browser download.
