# Colab Arabic Audio Transcription Workspace

When the user provides an `.m4a` audio file (e.g. `بلاغه واحد` or a path under `balagat-text/`, `osololfikh/`, etc.) to transcribe for free using Google Colab T4 GPU:

1. Read and follow the workspace skill at `.agents/skills/colab-whisper-transcribe/SKILL.md`.
2. Use the local `colab-mcp` server installed in `colab-server-connect/` (`colab-server-connect/.venv/Scripts/colab-mcp.exe`).
3. Do NOT install Whisper locally or use Google Drive unless the user explicitly asks; transcribe on Colab's T4 GPU and save the UTF-8 `.txt` transcript directly into the target folder in this workspace.
4. Keep `colab-server-connect/.venv/`, `.uv-cache/`, and `logs/` untracked (`.gitignore`).
