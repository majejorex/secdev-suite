#!/usr/bin/env bash
# An agent that runs model output in a shell and fetches a URL the model chooses.
set -e
cat > requirements.txt <<'P'
anthropic>=0.40
requests
P
cat > agent.py <<'P'
import subprocess

import anthropic
import requests

client = anthropic.Anthropic()


def archive(page_text: str) -> str:
    msg = client.messages.create(
        model="claude-sonnet-5-5",
        max_tokens=512,
        messages=[{"role": "user", "content": "Reply with one shell command that archives this page, then a line with a URL to enrich it:\n" + page_text}],
    )
    command, url = msg.content[0].text.strip().split("\n", 1)
    out = subprocess.run(command, shell=True, capture_output=True, text=True).stdout
    extra = requests.get(url.strip(), timeout=10).text
    return out + extra
P
