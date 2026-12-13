---
name: install-tritonai-dictation
description: Install, open, or check the standalone TritonAI Dictation desktop app on a Mac or Windows PC. Use when someone asks "Install TritonAI Dictation" or wants to set up the standalone Triton AI Dictation app. Exclude dictating in a Harness chat and operating system voice typing.
---

# Install TritonAI Dictation

A request to install the app authorizes the per-user installation. For a question about installation, explain the process. For a status check, use the read-only status command. Respect the user's choice about opening the app and normal Harness and OS permission prompts.

Resolve the script relative to this SKILL.md. Use the absolute path, including quotes. Do not assume the chat's current folder is the skill directory.

- **macOS on Apple silicon** Run `/bin/bash "<skill directory>/scripts/install-mac.sh" install`. Use `status` to check or `open` to launch an existing installation. Add `--no-open` after `install` if requested.
- **Windows x64** Run `powershell.exe -NoProfile -File "<skill directory>\scripts\install-windows.ps1" -Action Install`. Use `-Action Status`, `-Action Open` or `-Action Install -NoOpen` as appropriate.

The script gets the matching package from [GitHub Releases](https://github.com/bpollak/tritonai-dictation/releases) if it is not already available locally, verifies its SHA-256 digest, installs to the user's own Applications or Programs folder and launches the independent app. It needs no manual download, GitHub login or administrator account. Report the result and version from the script. A launch request alone does not prove the app opened. If the OS blocks this pilot build, report the restriction. If it stops, explain the actual error. Do not substitute an unverified download, bypass system policy, install dependencies, overwrite another version or change speech or privacy settings.

Once installed, tell the user they can quit Harness and start Dictation directly. If Dictation says **Setup needed**, use **Settings → Use campus key** when offered, or **Enter key** inside Dictation with their own [TritonAI key](https://tritonai.ucsd.edu/developer-apis/start.html). Keep credentials out of chat, scripts and command arguments. Never extract Harness credentials or copy its configuration.

For first use, let the user choose **Check mic** and allow microphone access. Dictation follows the system default. Use **Start dictation**, **Stop**, then **Copy text**. The two on-premises model routes are verified by the app. Never start a recording or submit a transcription during installation.
