# Send cheap questions to a local Ollama model instead of paid credits.
# Usage: .\ask-local.ps1 "explain this error: ..."      Other model: $env:MODEL = "qwen3.5:4b"
$model = if ($env:MODEL) { $env:MODEL } else { 'llama3.2:3b' }
ollama run $model ($args -join ' ')
