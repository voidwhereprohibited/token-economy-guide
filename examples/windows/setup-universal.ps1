# Run from your project folder:  powershell -ExecutionPolicy Bypass -File <path>\setup-universal.ps1
# Creates the shared AI files. Never overwrites a file that already exists.
$Kit = Join-Path $PSScriptRoot '..\universal'

function Copy-IfMissing($From, $To) {
    if (Test-Path $To) { Write-Host "skip (exists): $To" }
    else { Copy-Item (Join-Path $Kit $From) $To; Write-Host "created: $To" }
}

Copy-IfMissing 'AGENTS.md'  'AGENTS.md'
Copy-IfMissing 'HANDOFF.md' 'HANDOFF.md'
Copy-IfMissing 'CLAUDE.md'  'CLAUDE.md'      # one line: @AGENTS.md (no symlink needed)

New-Item -ItemType Directory -Force '.gemini' | Out-Null
Copy-IfMissing 'gemini-settings.json' '.gemini\settings.json'

foreach ($f in '.geminiignore', '.aiderignore', '.cursorignore') { Copy-IfMissing 'aiignore.txt' $f }

Write-Host "Done. Edit AGENTS.md and keep it short. Codex reads AGENTS.md natively."
