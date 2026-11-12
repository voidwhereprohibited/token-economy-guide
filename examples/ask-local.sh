#!/usr/bin/env bash
# Send cheap questions to a local Ollama model instead of paid credits.
# Usage: ./ask-local.sh "explain this error: ..."   (MODEL=llama3.2:3b by default)
MODEL="${MODEL:-llama3.2:3b}"
ollama run "$MODEL" "$*"
