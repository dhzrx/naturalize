#!/usr/bin/env bash
# Naturalize via curl against any OpenAI-compatible endpoint.
#
# Env vars:
#   OPENAI_API_KEY    — required
#   OPENAI_BASE_URL   — optional, defaults to https://api.openai.com/v1
#   NATURALIZE_MODEL  — optional, defaults to gpt-4o-mini
#
# Usage:
#   ./curl.sh < input.txt
#   echo "your AI-sounding text" | ./curl.sh
#
# For Hermes via OpenRouter:
#   export OPENAI_BASE_URL=https://openrouter.ai/api/v1
#   export OPENAI_API_KEY=sk-or-...
#   export NATURALIZE_MODEL=nousresearch/hermes-3-llama-3.1-405b

set -euo pipefail

BASE_URL="${OPENAI_BASE_URL:-https://api.openai.com/v1}"
MODEL="${NATURALIZE_MODEL:-gpt-4o-mini}"
API_KEY="${OPENAI_API_KEY:?OPENAI_API_KEY is required}"

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SYSTEM_PROMPT_FILE="$SCRIPT_DIR/../system-prompt.md"

if [ ! -f "$SYSTEM_PROMPT_FILE" ]; then
  echo "Error: system-prompt.md not found at $SYSTEM_PROMPT_FILE" >&2
  echo "Run this script from inside the naturalize repo." >&2
  exit 1
fi

# Read system prompt and user input
SYSTEM_PROMPT=$(cat "$SYSTEM_PROMPT_FILE")
USER_TEXT=$(cat)

if [ -z "$USER_TEXT" ]; then
  echo "Error: no input. Pipe text in: echo 'your text' | $0" >&2
  exit 1
fi

# Build the JSON payload using jq for safe string escaping
PAYLOAD=$(jq -n \
  --arg model "$MODEL" \
  --arg system "$SYSTEM_PROMPT" \
  --arg user "Naturalize this text:

$USER_TEXT" \
  '{
    model: $model,
    temperature: 0.7,
    messages: [
      {role: "system", content: $system},
      {role: "user", content: $user}
    ]
  }')

curl -sS "$BASE_URL/chat/completions" \
  -H "Authorization: Bearer $API_KEY" \
  -H "Content-Type: application/json" \
  -d "$PAYLOAD" \
  | jq -r '.choices[0].message.content'
