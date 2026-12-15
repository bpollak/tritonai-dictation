---
name: install-tritonai-dictation
description: Install, update, open or check the standalone TritonAI Dictation app on Mac or Windows. Use for “Install TritonAI Dictation”, “Update Triton AI Dictation” or a request to set up TritonAI voice typing. Exclude built-in chat and OS dictation.
---

# Install TritonAI Dictation

The repository is already configured. Do not ask for a repository, URL or ZIP. For questions, explain setup. For status or open requests, use the local commands below. For an install or update, use a fresh copy of the installer from [the official repository](https://github.com/bpollak/tritonai-dictation). Follow the README once to get the current main branch, even if a personal skill is cached. If already working from that fresh copy, continue here. Use the accompanying pinned files for an explicitly requested offline kit or tagged version.

Review the downloaded script. Resolve its path relative to the freshly fetched SKILL.md. Respect the user's choice about launch and any Harness or OS permission prompts.

Before opening Dictation, explain that Instant Start can keep the microphone on for up to 15 minutes after a dictation or when the connected Mac app opens with microphone permission. Dictation discards idle audio. Choose **Mic on** to pause until quit. Wait for the recording timer before speaking.

- **Apple silicon Mac** Run `/bin/bash "<skill directory>/scripts/install-mac.sh" install`. Use `status` or `open` for an existing app. Add `--no-open` after `install` if requested. Use the manifest's top-level version. For a recognized older build, have the user finish any recording and quit Dictation before upgrading. Report the backup location printed by the script.
- **Windows x64** Run `powershell.exe -NoProfile -File "<skill directory>\scripts\install-windows.ps1" -Action Install`. Use `-Action Status`, `-Action Open` or `-Action Install -NoOpen` as appropriate. Use the version in `windows.version`. Have the user finish recording and quit before an upgrade. Report the backup location.

The installer downloads the platform package from GitHub Releases if needed and verifies its checksum. No manual download, GitHub login or administrator account is needed. Report the verified version and distinguish a launch request from a confirmed open window. Never force quit, bypass device policy, replace an unknown build, extract Harness credentials, change privacy settings or record audio during installation.

After installation the user can quit Harness. If setup is needed, use an available campus connection or enter a personal [TritonAI key](https://tritonai.ucsd.edu/developer-apis/start.html) inside Dictation. Never put keys in chat or command arguments.

Point out **Settings → Setup & diagnostics → Choose a microphone or run checks** on both platforms. Users can check the connection, choose a microphone to remember on this device, check its level, verify the shortcut and test insertion with a sample sentence. Choose **Done** to resume dictation. Leave the checks to the user.

On Mac, point out **Dictate here**, Accessibility for insertion, **Hide to menu bar** and the shortcut shown in Dictation. Hold the shortcut in the target field, speak and release. Upgrades may require renewed macOS permissions. On Windows, choose **Hide to system tray**, click an editable field, hold **F8** by default, speak and release. Before connecting, **Test insertion** arms the next shortcut for 30 seconds with sample text. Use a blank document. On both platforms keep the cursor still with no selection. If insertion is uncertain, check the field first and reopen Dictation within two minutes to review. **Dictate here** in the app is for manual review and copy.

Dictation checks for updates at launch and daily while running. Choose **Update available → Download and Install** or check manually in **Settings → About & updates**. Save any text and settings first. Dictation verifies the signed release information and download, backs up the previous app and reopens. You can choose **Later** to keep working. If you have version 0.3.7 or earlier, ask Harness to “Update TritonAI Dictation” once to get the button.
