# Google Colab (T4 GPU) - Proven Free Arabic Transcription (`openai-whisper`)
# ----------------------------------------------------------------------------
# Avoids faster-whisper PyAV/libcublas.so.12 issues on Colab Python 3.13.
#
# [Cell 1] Install official openai-whisper:
# !pip install -q openai-whisper
#
# [Cell 2] Load model & transcribe with CUDA memory cleanup:
import gc
import os
import torch
import whisper

gc.collect()
if torch.cuda.is_available():
    torch.cuda.empty_cache()

audio_path = "/content/audio.wav"  # or list(uploaded.keys())[0]
model = whisper.load_model("large", device="cuda", in_memory=True)
result = model.transcribe(audio_path, language="ar", verbose=True)

output_file = os.path.splitext(audio_path)[0] + "_transcript.txt"
with open(output_file, "w", encoding="utf-8") as f:
    for segment in result["segments"]:
        start_m, start_s = divmod(int(segment["start"]), 60)
        end_m, end_s = divmod(int(segment["end"]), 60)
        timestamp = f"[{start_m:02d}:{start_s:02d} --> {end_m:02d}:{end_s:02d}]"
        txt = segment["text"].strip()
        if txt:
            f.write(f"{timestamp} {txt}\n")

del model
gc.collect()
if torch.cuda.is_available():
    torch.cuda.empty_cache()
