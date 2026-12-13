# TritonAI Dictation

Dictate into the text field where you're working on a Mac. The app runs independently after TritonAI Harness installs it. You can quit Harness and keep using Dictation.

## Install or update with TritonAI Harness

If **TritonAI Dictation** is in your Harness skills, just ask

> Install TritonAI Dictation.

To get updates, ask “Update TritonAI Dictation.” The skill finds the latest verified installer.

If your Harness does not have the skill yet, use this one-time setup prompt.

> Add the personal skill from https://github.com/bpollak/tritonai-dictation/tree/main/skills/install-tritonai-dictation to my Harness. Install TritonAI Dictation and open it.

No manual ZIP download, GitHub login or administrator account is required. Harness needs permission to download and run the installer.

| Platform | Current pilot | How it works |
| --- | --- | --- |
| Apple silicon, macOS 13 or newer | [0.3.6](https://github.com/bpollak/tritonai-dictation/releases/tag/v0.3.6) | Dictate at the cursor or review text in the app. |
| Windows x64 with WebView2 | [0.3.6](https://github.com/bpollak/tritonai-dictation/releases/tag/v0.3.6) | Review the result and choose **Copy text**. |

The Mac app is ad hoc signed and unnotarized. The Windows build is unsigned. Windows uses review and copy. Live audio still needs testing on a Windows device. If device policy blocks installation, keep protections in place and contact the distributor.

## First use

1. When the app says **Connected**, the saved connection is ready. If it says **Setup needed**, choose **Connect** and use an existing campus connection or enter your own [TritonAI Gateway key](https://tritonai.ucsd.edu/developer-apis/start.html) in Dictation. Keep credentials out of chat. The installer includes no key.
2. Choose **Check mic** and allow microphone access. Dictation follows your system's default input.
3. On Mac, enable **Insert at the cursor in other apps** in Settings. Allow TritonAI Dictation in macOS **Privacy & Security → Accessibility**. Choose **Hide to menu bar**.
4. Click a text field, hold the shortcut shown in Dictation (Right Option by default on new Macs), speak, then release. Keep the cursor in place until the text appears. If the bubble says **Review**, check the field first, then reopen Dictation from the menu bar within two minutes. Dictation never submits the field.

When the window is open, Triton listens while you speak. The waves behind him follow the microphone level. He writes during transcription and asks for a decision when a clip needs review or a retry. Reduce Motion switches to still poses. The background shortcut keeps the main window hidden.

Use **Start dictation** and **Stop** for in-app review. Audio is processed through the TritonAI Gateway using self-hosted models with cloud fallback disabled.

## Upgrading

Finish recording, then quit Dictation from the Mac menu bar or Windows system tray before updating. The installer verifies recognized earlier builds and keeps a rollback copy. Settings remain in place. macOS may ask for microphone or Accessibility permission again. If an enabled entry is stale, refresh only TritonAI Dictation's entry for the new copy in your Applications folder.

## Instructions for Harness

For each install or update, fetch a fresh copy of the default branch into a new temporary directory. This avoids using a cached skill or an old release tag. With Git, run

```sh
git clone --depth 1 --branch main https://github.com/bpollak/tritonai-dictation.git
```

Without Git, get the current commit SHA from [the main branch](https://api.github.com/repos/bpollak/tritonai-dictation/commits/main). Use that same 40-character SHA for all three downloads. Under the following base URL, download `SKILL.md`, `release.json` and the matching `scripts/install-mac.sh` or `scripts/install-windows.ps1`. Preserve the scripts directory.

```text
https://raw.githubusercontent.com/bpollak/tritonai-dictation/<SHA>/skills/install-tritonai-dictation/
```

If the user asked to add the skill, copy the complete `skills/install-tritonai-dictation` folder to the personal skills directory in Harness. Keep any independent edits and verify discovery in a new thread.

Review the [skill](skills/install-tritonai-dictation/SKILL.md) and installer. From the directory containing SKILL.md run the matching command.

**Apple silicon Mac**

```sh
/bin/bash "./scripts/install-mac.sh" install
```

**Windows x64**

```powershell
powershell.exe -NoProfile -File ".\scripts\install-windows.ps1" -Action Install
```

Report the verified version for this platform and whether the app opened. Respect permission prompts. Stop on a checksum mismatch, unknown installation or policy block. Never request a key in chat or start a recording during installation.
