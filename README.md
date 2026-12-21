# TritonAI Dictation

Click where you want to write, hold your dictation key and speak. When you release the key, your words appear at your cursor on Mac or Windows. The app runs independently after TritonAI Harness installs it. You can quit Harness and keep using Dictation.

Open **Settings** with the button in the upper right corner. On Mac, choose **TritonAI Dictation → Settings…** or press **Command and comma** while Dictation is active. When the window is hidden, click the Dictation icon in the menu bar and choose **Settings…**.

Open **Settings → About & updates** at any time, including before connecting, to read the [Privacy Statement](https://tritonai.ucsd.edu/dictation/privacy.html) and [Terms of Use](https://tritonai.ucsd.edu/dictation/terms.html) in your browser.

## Install or update with TritonAI Harness

If **TritonAI Dictation** is in your Harness skills, just ask

> Install TritonAI Dictation.

To get updates, ask “Update TritonAI Dictation.” The skill finds the latest verified installer.

If your Harness does not have the skill yet, use this one-time setup prompt.

> Add the personal skill from https://github.com/bpollak/tritonai-dictation/tree/main/skills/install-tritonai-dictation to my Harness. Install TritonAI Dictation and open it.

No manual ZIP download, GitHub login or administrator account is required. Harness needs permission to download and run the installer.

| Platform | Current pilot | How it works |
| --- | --- | --- |
| Apple silicon, macOS 13 or newer | [0.3.41](https://github.com/bpollak/tritonai-dictation/releases/tag/v0.3.41) | Dictate at the cursor or review text in the app. |
| Windows x64 with WebView2 | [0.3.41](https://github.com/bpollak/tritonai-dictation/releases/tag/v0.3.41) | Hold **F8** to dictate at the cursor or review text in the app. |

The Mac app is signed with Developer ID and notarized by Apple. The Windows build is unsigned. Live audio still needs testing on a Windows device. If device policy blocks installation, keep protections in place and contact the distributor.

## First use

1. Wait for **Connected** before using the shortcut. If you see **Use campus key** on Mac, choose it to reconnect. If you see **Connect**, choose it and use your [TritonAI Gateway key](https://tritonai.ucsd.edu/developer-apis/start.html) in Dictation. Keep keys out of chat.
2. Open **Settings → Setup & diagnostics** and select **Choose a microphone or run checks**. Use the system default or choose a microphone to use across restarts. Choose **Check mic** for a local level check. If prompted, allow access and try again.
3. Enable **Insert at the cursor in other apps** in Settings. On a Mac, if you see **Type in other apps**, choose **Open Accessibility**. In **System Settings → Privacy & Security → Accessibility**, turn on **TritonAI Dictation** and return to the app. Try the sample sentence below, then close Setup and choose **Hide to menu bar**. On Windows, choose **Hide to system tray**.
4. Click a text field, hold the shortcut shown in Dictation (Right Option on Mac or F8 on Windows by default). Start speaking when the timer appears, then release the key when you finish. Keep the cursor in place until the text appears. If the bubble says **Review**, check the field first, then reopen Dictation from the menu bar or tray within two minutes. Dictation never submits the field.

If a check fails, open **Support report** in the same window. You can check microphone startup, transcription and insertion times for your last completed dictation. Review it before choosing **Copy report**. That puts the report on your clipboard. You decide whether to share it. It leaves out your key, audio, transcript and microphone name. Never send a key to support.

On Mac, click inside **Message** in Muse or **Ask anything** in Antigravity. Keep that chat in front until your draft appears. You decide when to send it.

To test an editor without recording, open **Settings → Setup & diagnostics** and select **Choose a microphone or run checks**, then **Test insertion**.

Use an editable field with no text selected. If you change fields, move the cursor or use an unsupported editor, Dictation may keep the result for review.

Open **Settings → Setup & diagnostics** and select **Choose a microphone or run checks**. This pauses shortcut dictation. Choose **Check connection** to verify your saved Gateway key or **Connect** to set one up. Use your saved shortcut in this window and look for **Detected**. To try insertion without recording, choose **Test insertion**, click a blank field in another app and use your shortcut within 30 seconds. On a Mac, try a blank TextEdit document. If you see the sentence about a revised agenda, return to Dictation and choose **I see the text**. If the document stays blank, check Accessibility and try again. On Windows, check for the sample sentence and choose **Done**.

Harness can set up your own key when it installs or updates Dictation. On a Mac it uses an owner-only file. On Windows it uses Windows Credential Manager. Ask Harness to install without the key if you prefer to enter one yourself. The installer includes no key.

**Preview text** shows a written example immediately without recording you.

When the window is open, Triton listens while you speak. The waves behind him follow the microphone level. He writes during transcription and asks for a decision when a clip needs review or a retry. Reduce Motion switches to still poses. The background shortcut keeps the main window hidden.

Use **Dictate here** and **Stop** for in-app review. Audio is processed through the TritonAI Gateway using self-hosted models with cloud fallback disabled.

### Instant Start

Instant Start works automatically. On a Mac, opening Dictation with a verified connection and microphone permission can turn on your mic. On Mac and Windows, starting a dictation can also turn it on. Signing in to your computer with **Launch at login** leaves the mic off.

The mic can stay on for up to 15 minutes after your last dictation, even while you use other apps. On Mac, only built-in and USB inputs stay on between recordings. A Bluetooth headset on Windows may sound different while the mic is on. Dictation discards idle audio. The microphone light may stay on, battery use may increase and other audio apps may sound different. Wait for the recording timer before you speak.

On Mac, when the mic is ready, pressing your dictation modifier key briefly holds audio in memory while Dictation checks the shortcut. If you use another key with it or the shortcut is rejected, Dictation discards that audio. If the shortcut starts a recording, the audio becomes part of it. Dictation sends audio to the Gateway only after you finish a recording and confirm any required prompt.

Instant Start has no switch. The app menu shows **Mic on** while the mic is ready. To turn the mic off sooner, choose **Cancel and clear** in the app menu, lock your computer or quit the app. Closing or hiding the window leaves it ready. Reaching 15 minutes leaves a recording in progress under your control. Use **Stop** to finish or **Cancel** to discard it.

### Find a setting

Open **Settings** and choose a section on the left. In a small window, use the menu at the top. You can switch sections while you edit. Choose **Save settings** once to keep all your changes or **Cancel** to discard them.

- **Dictation** controls how you start speaking and where your words go. Hold the key while you talk or press it once to start and again to stop.
- **Speech** lets you choose a spoken language.
- **Writing style** shows how cleanup and formatting change an example as you edit.
- **App formatting** lets you choose a different writing style for each supported app.
- **Vocabulary** lets you correct names or phrases that Dictation gets wrong.
- **Text shortcuts** saves messages you can insert by saying a short phrase.
- **Voice commands** lets you say punctuation and line breaks.
- **Setup & diagnostics** manages your connection. Select **Choose a microphone or run checks** to test your microphone, shortcut and permissions. Save or cancel edits before opening the checks. Dictation remembers your microphone on this computer. Select **System default** to clear that choice.
- **About & updates** has the update button, release notes, guide, privacy statement and terms of use.

### Save a message and use it again

In **Settings → Text shortcuts**, enter a name such as “my introduction” and the text to insert. Choose **Save settings**. Start dictating, say only “insert my introduction” and stop. This works without voice commands or AI cleanup. Dictation matches the whole recording and uses the text exactly as saved.

Save up to 20 shortcuts. Use letters, numbers and spaces in names up to 48 characters. Each message can be up to 1,500 characters. The app keeps your shortcuts in plain text on this device. Leave out private details. To delete one, choose **Remove** and **Save settings**.

### Correct yourself as you speak

In **Settings → Writing style**, turn on **Use spoken corrections**. Say “Let’s meet Tuesday, actually Wednesday” or “Let’s meet Tuesday, I mean Wednesday” to get “Let’s meet Wednesday.” This works with matching weekdays, months, words like today and tomorrow, or parts of the day. It leaves names and amounts alone. Check **Original** before using a result.

### Use campus names

In **Settings → Vocabulary**, turn on **Use UC San Diego spellings** for names like TritonAI, TritonGPT, UCPath, Kuali and Geisel Library. Your own spelling wins for the same phrase. These edits happen on your device. Dictation does not send saved lists or messages to the Gateway. The words you say are still sent for transcription.

### Recover text

Check the original field first. **Copy last dictation** in the Mac menu bar or Windows system tray puts the current result on your clipboard. It is available for up to two minutes, until you clear it, close the window or start a new recording.

### Dictate a longer message

In **Settings → Dictation**, **Record for up to 5 minutes** is on by default. Choose **Press to start and stop** if you prefer to let go of the key while talking. Turn off the five-minute setting for a one-minute limit. If you reach either limit, open Dictation and choose **Send clip** or **Discard** within 60 seconds. If you stop early, the app sends the recording when you stop. Dictation splits long recordings into sections. If a section returns no usable text, the app stops before inserting a partial result. Choose **Retry once** within 60 seconds when offered. Dictation keeps completed sections in memory and resumes at the interrupted section. Review long results for missed words.

### AI cleanup and custom vocabulary

**Dictate here** checks plain, unpunctuated speech by default. Dictation skips the second model request for text that already has punctuation or contains numbers. Cohere Transcribe handles speech. For eligible English text, UC-hosted DeepSeek 4.1 Flash can approve an initial capital and final period. If cleanup is unavailable, Dictation keeps the transcription. The keyboard shortcut skips AI cleanup by default.

Choose **Vocabulary** on the main screen or in **Settings**. Under **When you see**, enter the phrase that Dictation gets wrong. Under **Write instead**, enter your preferred spelling. For example, change **triton ai** to **TritonAI**. Choose **Save settings**. Edit or remove a row and save to change it.

The list starts empty. Save up to 50 phrases on this device. Avoid sensitive terms. Dictation applies whole phrases locally, even with AI cleanup off. The list is never sent to the Gateway. Use **Original** to review the speech transcript before copying.

**Choose the language you speak**

In **Settings → Speech**, choose English, Spanish or French and save. This sets the language of your speech. English is the default. Spanish and French keep the original transcription unless you choose **AI prompt**. English cleanup, vocabulary and voice commands stay saved for when you switch back.

**Organize an AI prompt**

Choose **AI prompt** under **Writing style** or for one app under **App formatting**. Say “Draft an email. Context: orientation starts Friday. Keep it brief.” Dictation groups the request under Task, Context and Requirements on your device. It leaves simple requests alone. Review your prompt in the destination app before sending it.

**Start Dictation when you sign in**

Open **Settings → Setup & diagnostics**, turn on **Launch at login** and choose **Save settings**. The next time you sign in, look for Dictation in the Mac menu bar or Windows system tray. It checks for updates and checks your saved connection if you have one. It leaves the microphone off. Turn the switch off and save again to stop automatic startup.

**Choose a format for one app**

In **Settings → App formatting**, choose an app, then a format. For example, choose **Chat** for Teams and **Email** for Outlook. Check the example and choose **Save settings**. Use your dictation shortcut with **Insert at the cursor in other apps** turned on. A browser choice applies to every tab.

Choose **No extra formatting** to skip formatting in one app. Choose **Use writing style** and save to remove the exception. Apps without an exception follow the choice in **Writing style**.

### Writing style

Choose **Style** on the main screen or **Writing style** in **Settings**. Try a switch or select a format. Compare the example with the result below it. No microphone or internet connection is needed for this preview. It uses a built-in sentence and leaves out your personal vocabulary. **Automatic by app** shows an Outlook example. These choices start off and work even when AI cleanup is off.

- **Remove filler words** skips standalone sounds such as “um,” “uh” and “erm.” It keeps words such as “like” and “you know.”
- **Remove false starts** shortens repeated openings such as “we should, we should go” and interrupted words such as “doc- document.”
- **Formatting** lets you select a style for all dictation, choose **Automatic by app** for the shortcut, or leave **No extra formatting** selected. With automatic formatting or an app exception and cursor insertion on, Dictation checks the destination app locally when you start the shortcut. It uses the app identity without reading the document, window title or website address. The app list is built in. Only the exceptions you choose are saved on this computer. Dictation does not keep a history of detected apps or send their names to the Gateway.

| Style | Examples of automatic destinations | What changes in simple sentences |
|---|---|---|
| Email | Outlook, Apple Mail | Starts the message on a new paragraph after a greeting such as “Hi team,” and applies sentence capitalization and punctuation. |
| Chat | Teams, Slack, and on Mac, Messages, Muse and Antigravity | Removes a short message’s final period. Keeps questions and exclamations. |
| Document | Word, Notepad, Pages, Notes and TextEdit | Capitalizes the opening word and adds a missing final period. |

Without an exception, automatic mode leaves browser tabs, unknown apps, Antigravity IDE and recordings made in Dictation at their usual formatting. Choose a specific style manually for webmail or browser chat. Explicit voice commands take priority over style. Vocabulary applies last. Some editors receive line breaks as spaces during cursor insertion.

### Voice commands

Choose **Commands** on the main screen or **Voice commands** in **Settings**, turn on **Use commands**, then choose **Save settings**. This setting starts off. Choose **Preview text** to see an example without recording. Use **Original** to compare the words with the formatted text.

Say “dictation” before each command. For example, “Ready dictation question mark” becomes “Ready?” You can say **comma**, **period**, **question mark**, **exclamation point**, **colon**, **semicolon** or **dash** after “dictation”. Say **dictation new line** for one break, **dictation new paragraph** for a blank line or **dictation bullet** before each list item.

Commands work on the transcript, even when AI cleanup is off. They run on this device before your vocabulary rules. They never press Enter or submit a message. In Windows and Mac web editors, cursor insertion can turn line breaks into spaces.

## Upgrading

Read the [Dictation release notes](https://tritonai.ucsd.edu/dictation/release-notes.html) in **Settings → About & updates** or from the update prompt before installing. Dictation checks for updates at launch and daily while running. Choose **Update available → Download and Install** or check manually in **Settings → About & updates**. Save any text and settings first. Dictation verifies the signed release information and download, backs up the previous app and reopens. You can choose **Later** to keep working. If you have version 0.3.7 or earlier, ask Harness to “Update TritonAI Dictation” once to get the button.

For a Harness upgrade, finish recording, then quit Dictation from the Mac menu bar or Windows system tray before updating. The installer verifies recognized earlier builds and keeps a rollback copy. Settings remain in place.

### Upgrading from 0.3.10 or earlier on Mac

Version 0.3.11 introduced a consistent signing identity so macOS can recognize Dictation across future updates. You may need to approve Microphone or Accessibility once during this change. If insertion still fails with Accessibility turned on, open **System Settings → Privacy & Security → Accessibility**. Remove only the old TritonAI Dictation entry and add the updated app from your Applications folder.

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
