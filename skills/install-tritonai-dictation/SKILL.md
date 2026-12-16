---
name: install-tritonai-dictation
description: Install, update, open or check the standalone TritonAI Dictation app on Mac or Windows. Use for “Install TritonAI Dictation”, “Update Triton AI Dictation” or a request to set up TritonAI voice typing. Exclude built-in chat and OS dictation.
---

# Install TritonAI Dictation

The repository is already configured. Do not ask for a repository, URL or ZIP. For questions, explain setup. For status or open requests, use the local commands below. For an install or update, use a fresh copy of the installer from [the official repository](https://github.com/bpollak/tritonai-dictation). Follow the README once to get the current main branch, even if a personal skill is cached. If already working from that fresh copy, continue here. Use the accompanying pinned files for an explicitly requested offline kit or tagged version.

Review the downloaded script. Resolve its path relative to the freshly fetched SKILL.md. Respect the user's choice about launch and any Harness or OS permission prompts.

Before opening Dictation, explain that Instant Start can keep the microphone on for up to 15 minutes after the last dictation or when the connected Mac app opens with microphone permission. Dictation discards idle audio. Instant Start has no switch. The app menu shows **Mic on** while the microphone is ready. Locking the computer, **Cancel and clear** in the app menu or quitting turns the microphone off. Wait for the recording timer before speaking.

Every install, update or open through Harness gives Dictation the user's own TritonAI key from this Harness session, so no key entry is needed. Tell the user before running the script. On a Mac the key is saved in an owner-only file. On Windows it is saved in Windows Credential Manager under Dictation's own entry. If they decline, add `--no-key` on a Mac or `-NoKey` on Windows. The script reads the key only from its own environment. Run it exactly as shown, with no key in the command, and never print the environment or read Harness settings or secret files.

- **Apple silicon Mac** Run `/bin/bash "<skill directory>/scripts/install-mac.sh" install`. Use `status` or `open` for an existing app. Add `--no-open` after `install` if requested, and `--no-key` after `install` or `open` to skip the key. Relay what the script says about the key. An existing key file is left unchanged. Use the manifest's top-level version. For a recognized older build, have the user finish any recording and quit Dictation before upgrading. Report the backup location printed by the script.
- **Windows x64** Run `powershell.exe -NoProfile -File "<skill directory>\scripts\install-windows.ps1" -Action Install`. Use `-Action Status`, `-Action Open` or `-Action Install -NoOpen` as appropriate, and add `-NoKey` to skip the key. Relay what the script says about the key. A saved key or an explicit Disconnect is left unchanged. Use the version in `windows.version`. Have the user finish recording and quit before an upgrade. Report the backup location.

The installer downloads the platform package from GitHub Releases if needed and verifies its checksum. No manual download, GitHub login or administrator account is needed. Report the verified version and distinguish a launch request from a confirmed open window. Never force quit, bypass device policy, replace an unknown build, read Harness settings or secret files, change privacy settings or record audio during installation.

After installation the user can quit Harness. Dictation should show **Connected** by itself. If the script reports no key, choose **Connect** in Dictation and enter a personal [TritonAI key](https://tritonai.ucsd.edu/developer-apis/start.html) there. Never put keys in chat or command arguments.

Point out **Settings → Setup & diagnostics → Choose a microphone or run checks** on both platforms. Users can check the connection, choose a microphone to remember on this device, check its level, verify the shortcut and test insertion with a sample sentence. Choose **Done** to resume dictation. Leave the checks to the user.

On Mac, point out **Dictate here**, Accessibility for insertion, **Hide to menu bar** and the shortcut shown in Dictation. Hold the shortcut in the target field, speak and release. Upgrades may require renewed macOS permissions. On Windows, choose **Hide to system tray**, click an editable field, hold **F8** by default, speak and release. Before connecting, **Test insertion** arms the next shortcut for 30 seconds with sample text. Use a blank document. On both platforms keep the cursor still with no selection. If insertion is uncertain, check the field first and reopen Dictation within two minutes to review. **Dictate here** in the app is for manual review and copy.

Dictation checks for updates at launch and daily while running. Choose **Update available → Download and Install** or check manually in **Settings → About & updates**. Save any text and settings first. Dictation verifies the signed release information and download, backs up the previous app and reopens. You can choose **Later** to keep working. If you have version 0.3.7 or earlier, ask Harness to “Update TritonAI Dictation” once to get the button.
