# Claude Code UserPromptSubmit hook (Windows). Warns when the session transcript gets big.
# Whatever this prints is shown to Claude, which then tells you.
$data = [Console]::In.ReadToEnd() | ConvertFrom-Json
$t = $data.transcript_path
if (-not $t -or -not (Test-Path $t)) { exit 0 }
$kb = [int]((Get-Item $t).Length / 1KB)
if ($kb -gt 400) {
    Write-Output "NOTE FOR ASSISTANT: tell the user: this session transcript is ${kb}KB. Write HANDOFF.md, then /clear to stop paying for old context."
}
exit 0
