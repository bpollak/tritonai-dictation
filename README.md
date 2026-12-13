# TritonAI Dictation

A standalone desktop app for English dictation. This public pilot supports Apple silicon Macs running macOS 13 or newer and Windows x64 PCs with Microsoft Edge WebView2.

## Install with TritonAI Harness

Paste this into a new Harness chat on the computer where you want to dictate.

> Install and open TritonAI Dictation from https://github.com/bpollak/tritonai-dictation. Follow the README for my computer.

Include the link so Harness can find the installer on a new computer. The installer downloads the matching [v0.2.1 release](https://github.com/bpollak/tritonai-dictation/releases/tag/v0.2.1), checks its SHA-256 digest, installs it for your account and requests launch. You can quit Harness afterward. Open **TritonAI Dictation** from your Applications folder or Windows Start menu.

You don't need a GitHub account, administrator access or a manual ZIP download. Harness needs permission to download files and run the installer. The Mac build is ad hoc signed and hasn't been notarized. The Windows build is unsigned and still needs native Windows testing. If your computer blocks the pilot, keep security settings in place and contact the distributor.

## First use

1. In Dictation, open **Settings** and choose **Use campus key** if available. Otherwise use **Enter key** with your own [TritonAI Gateway key](https://tritonai.ucsd.edu/developer-apis/start.html). Keep keys out of chat.
2. Select **Check mic** and grant microphone access when prompted. Dictation uses your system's default input.
3. Select **Start dictation**, speak, then select **Stop**. Use **Copy text** to paste the result into another app.

Audio goes to UC San Diego's TritonAI Gateway for transcription. The app checks for self-hosted, on-premises Cohere Transcribe and uses GLM 5.3 Flash for optional cleanup. It requests no cloud fallback. Installation itself doesn't record audio.

## Instructions for Harness

For an install request, use a fresh temporary directory. Fetch the tagged installer with the command below if Git is available.

```sh
git clone --depth 1 --branch v0.2.1 https://github.com/bpollak/tritonai-dictation.git
```

Without Git, download `SKILL.md`, `release.json` and the appropriate script from the [tagged installer](https://github.com/bpollak/tritonai-dictation/tree/v0.2.1/skills/install-tritonai-dictation). Use the following HTTPS base URL and keep the script under `scripts/`.

```text
https://raw.githubusercontent.com/bpollak/tritonai-dictation/v0.2.1/skills/install-tritonai-dictation/
```

Read [SKILL.md](skills/install-tritonai-dictation/SKILL.md) and review the script. From the directory containing `SKILL.md`, run only the command for this computer.

**Apple silicon Mac**

```sh
/bin/bash "./scripts/install-mac.sh" install
```

**Windows x64**

```powershell
powershell.exe -NoProfile -File ".\scripts\install-windows.ps1" -Action Install
```

Respect system and Harness permission prompts. Stop on an integrity error or policy block. Report the verified version and whether the app opened. Leave key entry and microphone setup to the user.
