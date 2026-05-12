"""
Naturalize against any OpenAI-compatible endpoint.

Works with:
  - OpenAI (api.openai.com)
  - OpenRouter (openrouter.ai/api/v1) — Hermes, Llama, etc.
  - Together AI (api.together.xyz/v1)
  - Anyscale, Fireworks, DeepInfra, LiteLLM proxy
  - Self-hosted vLLM / TGI / Ollama (with --enable-openai-api)

Usage:
  pip install openai
  export OPENAI_API_KEY=sk-...           # or your provider's key
  export OPENAI_BASE_URL=https://...     # optional; defaults to OpenAI
  python python-openai.py < input.txt
  # or:
  echo "Your AI-sounding text here" | python python-openai.py
"""

import os
import sys
from pathlib import Path
from openai import OpenAI


def load_system_prompt() -> str:
    """Load system-prompt.md from the repo root (one level up from examples/)."""
    here = Path(__file__).resolve().parent
    prompt_path = here.parent / "system-prompt.md"
    if not prompt_path.exists():
        raise FileNotFoundError(
            f"Could not find system-prompt.md at {prompt_path}. "
            "Run this script from inside the naturalize repo."
        )
    return prompt_path.read_text(encoding="utf-8")


def naturalize(text: str, model: str = "gpt-4o-mini") -> str:
    client = OpenAI(
        base_url=os.environ.get("OPENAI_BASE_URL"),
        api_key=os.environ.get("OPENAI_API_KEY"),
    )
    response = client.chat.completions.create(
        model=model,
        messages=[
            {"role": "system", "content": load_system_prompt()},
            {"role": "user", "content": f"Naturalize this text:\n\n{text}"},
        ],
        temperature=0.7,
    )
    return response.choices[0].message.content


def main():
    model = os.environ.get("NATURALIZE_MODEL", "gpt-4o-mini")
    text = sys.stdin.read().strip()
    if not text:
        print(
            "No input. Pipe text in: echo 'your text' | python python-openai.py",
            file=sys.stderr,
        )
        sys.exit(1)
    print(naturalize(text, model=model))


if __name__ == "__main__":
    main()
