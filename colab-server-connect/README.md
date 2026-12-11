# Colab Server Connect (Local Isolated MCP Setup)

এই ফোল্ডারে Google Colab MCP (`colab-mcp`) আলাদাভাবে ইনস্টল ও কনফিগার করা আছে, যাতে সিস্টেমের অন্য প্রজেক্টের সাথে কোনো ঝামেলা না হয় এবং সব সময় সহজে ব্যবহার করা যায়।

## ফোল্ডারের কাঠামো
- `.venv/` — Python 3.13 ভার্চুয়াল এনভায়রনমেন্ট (`uv` ও `colab-mcp`, Git-এ ইগনোর করা)
- `.uv-cache/` — `uv` প্যাকেজ ক্যাশ (Git-এ ইগনোর করা)
- `logs/` — `colab-mcp` সার্ভারের লগ ফাইল (Git-এ ইগনোর করা)
- `setup.ps1` — নতুন পিসিতে এক ক্লিকে `.venv`, `uv`, ও `colab-mcp` সেটআপ করার স্ক্রিপ্ট
- `update.ps1` — ভবিষ্যতে `colab-mcp` আপডেট করার পাওয়ারশেল স্ক্রিপ্ট
- `mcp-snippet.json` — `mcp_config.json`-এর ব্যাকআপ কনফিগারেশন
- `whisper_colab_template.py` — Colab T4 GPU-তে পরীক্ষিত `openai-whisper` (`large`) কোড টেমপ্লেট

## নতুন পিসিতে সেটআপ
```powershell
powershell -ExecutionPolicy Bypass -File E:\colab\colab-server-connect\setup.ps1
```
তারপর `mcp-snippet.json`-এর কনফিগারেশন `~/.gemini/config/mcp_config.json`-এ যোগ করুন।

## ব্যবহারের নিয়ম
1. Chrome ব্রাউজারে কাঙ্ক্ষিত Google অ্যাকাউন্ট আগে থেকেই লগইন রাখুন (কানেক্ট করার পর অ্যাকাউন্ট বদলালে WebSocket কেটে যায়)।
2. Colab নোটবুকে **Runtime > Change runtime type > T4 GPU** সিলেক্ট করুন।
3. এজেন্টকে শুধু অডিও ফাইলের নাম/পাথ দিলেই `.agents/skills/colab-whisper-transcribe/SKILL.md` অনুযায়ী কাজ সম্পন্ন করে সরাসরি পিসির ফোল্ডারে `.txt` ফাইল সেভ করে দেবে।

## আপডেট করার নিয়ম
```powershell
powershell -ExecutionPolicy Bypass -File E:\colab\colab-server-connect\update.ps1
```
