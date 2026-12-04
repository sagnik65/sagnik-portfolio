# TraceLab

An original, browser-based source inspection workbench inspired by evidence-led reverse-engineering workflows: inspect a target, trace references, and keep findings connected to source evidence.

## What it does
- Loads JavaScript, JSX, TypeScript, TSX, MJS, CJS, HTML, CSS and JSON files, including folder selection.
- Detects named functions/classes, imports, HTML script references, DOM event listeners, network interfaces, browser storage, common runtime bridges and Express-style route registrations.
- Resolves relative imports against loaded files and displays a module relationship map.
- Flags selected code patterns for manual review with exact file and line references.
- Opens evidence at the matching source line and exports a JSON report.

## Privacy
Analysis runs in the browser tab. Selected files are not uploaded to a server. TraceLab reads source text only and does not execute files under inspection.

## Scope and limitations
This first version is a static source inspector for web application code. It does not decompile native binaries, inspect APK or firmware internals, attach to live processes, perform runtime tracing, or determine exploitability. Review signals are prompts for human inspection, not vulnerability verdicts. Import resolution is limited to relative paths among files supplied to the workspace.

## Run locally
Open `index.html` in a modern browser. Folder selection works best in Chromium-based browsers.

## Live
https://sagnik65.github.io/sagnik-portfolio/trace-lab/
