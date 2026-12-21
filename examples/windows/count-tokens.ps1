# Rough token estimate.  Usage: .\count-tokens.ps1 AGENTS.md CLAUDE.md HANDOFF.md
# Current Claude models: ~2.5 characters per token. Most other models: ~4.
# For a better Claude number, run /context in Claude Code.
foreach ($f in $args) {
    if (-not (Test-Path $f -PathType Leaf)) { Write-Host "$f : not found"; continue }
    $chars = [IO.File]::ReadAllText((Resolve-Path $f).ProviderPath).Length
    Write-Host ("{0}: ~{1} tokens on current Claude models, ~{2} on most others (re-sent every turn if it's an instructions file)" -f $f, [int]($chars / 2.5), [int]($chars / 4))
}
