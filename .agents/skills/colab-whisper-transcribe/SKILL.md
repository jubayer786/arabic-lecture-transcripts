---
name: colab-whisper-transcribe
description: >-
  End-to-end proven workflow to transcribe Arabic lecture .m4a audio files for
  free using Google Colab (T4 GPU) via colab-mcp and save [MM:SS --> MM:SS]
  UTF-8 transcripts directly to the local workspace without Google Drive.
---

# Colab T4 Arabic Whisper Transcription Workflow

Follow this exact battle-tested workflow whenever the user gives an audio file in this workspace to transcribe via Google Colab.

## Known Pitfalls to Avoid

1. **Do NOT use `faster-whisper` on Colab Python 3.13**:
   - Decoding `.ogg`/`.m4a` triggers `TypeError: open() got an unexpected keyword argument 'metadata_errors'` (PyAV version mismatch).
   - Passing a NumPy array triggers `RuntimeError: Library libcublas.so.12 is not found or cannot be loaded`.
2. **Always use official `openai-whisper` (`large` model)**:
   - Install with `!pip install -q openai-whisper`.
   - Load with `whisper.load_model("large", device="cuda", in_memory=True)`.
3. **Avoid 3-minute MCP tool timeouts**:
   - `colab-mcp` tool calls time out at 3 minutes (`context deadline exceeded`).
   - Run `model.transcribe(...)` inside a Python `threading.Thread`, redirecting stdout to `/content/whisper_progress.log` and writing `/content/status.json`.
   - Note: `contextlib.redirect_stdout` redirects `sys.stdout` globally in the IPython kernel, so status-check cells should return an expression (e.g. `(status, last_lines)`) rather than calling `print()` while transcription is running.
4. **Prevent CUDA Out-Of-Memory (OOM)**:
   - Before loading and after transcribing, always run:
     ```python
     gc.collect()
     if torch.cuda.is_available():
         torch.cuda.empty_cache()
     ```
5. **Avoid `localhost.run` for large files**:
   - Free SSH tunnels throttle/drop payloads around ~1 MB.
   - Instead, compress locally with `ffmpeg` to 16 kHz mono Opus (`.ogg`), XOR-encrypt with a random 32-byte key in memory, upload the encrypted blob with `User-Agent: curl/8.4.0` to `https://litterbox.catbox.moe/resources/internals/api.php` (`time=1h`, filename `audio.ogg`), download and decrypt inside Colab, and convert to 16 kHz mono `.wav` via `ffmpeg` on Colab.

---

## Step-by-Step Procedure

### 1. Connect Colab MCP
- Call `open_colab_browser_connection` on `colab-mcp`.
- Make sure the user has their Chrome Colab tab open and logged into their desired Gmail account **before** approving the connection (switching Gmail reloads the page and drops the `#mcpProxyToken` WebSocket).
- Confirm the runtime has a T4 GPU:
  ```python
  !nvidia-smi --query-gpu=name,memory.total --format=csv,noheader
  ```

### 2. Install & Load `openai-whisper` on Colab T4
Cell 1:
```python
!pip install -q openai-whisper
```
Cell 2:
```python
import gc, time, torch, whisper
gc.collect()
if torch.cuda.is_available():
    torch.cuda.empty_cache()
model = whisper.load_model("large", device="cuda", in_memory=True)
```

### 3. Compress Locally & Transfer Encrypted Audio
On Windows locally (using installed `ffmpeg`):
```powershell
ffmpeg -y -i "<input.m4a>" -ac 1 -ar 16000 -c:a libopus -b:a 20k -application voip "<scratch/audio_16k.ogg>"
```
Encrypt with a random 32-byte SHA-256 keystream in Python (`secrets.token_bytes(32)`), POST to `https://litterbox.catbox.moe/resources/internals/api.php` with `headers={"User-Agent": "curl/8.4.0"}`, `data={"reqtype": "fileupload", "time": "1h"}`, `files={"fileToUpload": ("audio.ogg", enc, "audio/ogg")}`.

On Colab: download, verify byte length, decrypt to `/content/audio_16k.ogg`, and convert to `/content/audio_16k.wav`:
```python
subprocess.run(
    ["ffmpeg", "-y", "-i", "/content/audio_16k.ogg", "-ar", "16000", "-ac", "1", "/content/audio_16k.wav"],
    check=True, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL
)
```

### 4. Run Background Transcription & Poll Safely
Run `model.transcribe("/content/audio_16k.wav", language="ar", verbose=True)` inside a `threading.Thread` writing `/content/whisper_progress.log`, `/content/status.json`, and `/content/transcript.txt` with format:
```python
start_m, start_s = divmod(int(segment["start"]), 60)
end_m, end_s = divmod(int(segment["end"]), 60)
timestamp = f"[{start_m:02d}:{start_s:02d} --> {end_m:02d}:{end_s:02d}]"
line = f"{timestamp} {segment['text'].strip()}"
```
Use `schedule` (e.g., 180-300s intervals) and check `(status.json, last_lines)` via `run_code_cell` as an expression until `state == "done"`.

### 5. Fetch Transcript & Clean Up GPU Memory
Once `state == "done"`:
1. Free GPU memory (`del model; gc.collect(); torch.cuda.empty_cache()`).
2. Print `/content/transcript.txt` in 500-line slices (`lines[:500]`, `lines[500:1000]`, ...) via `run_code_cell`.
3. Assemble the saved JSON stdout files locally with Python and write UTF-8 directly to `<target_folder>/<audio_stem>.txt`.
