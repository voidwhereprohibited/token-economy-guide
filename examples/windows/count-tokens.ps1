# Rough token estimate (~4 characters per token).  Usage: .\count-tokens.ps1 AGENTS.md CLAUDE.md HANDOFF.md
foreach ($f in $args) {
    if (-not (Test-Path $f)) { Write-Host "$f : not found"; continue }
    $chars = (Get-Item $f).Length
    Write-Host ("{0}: ~{1} tokens (re-sent every turn if it's an instructions file)" -f $f, [int]($chars / 4))
}
