# VSCode Context Menu Generator

Add “Open with VS Code” to the Windows File Explorer right-click menu for files and folders. This repo ships a PowerShell script that writes the needed registry keys so you can launch Visual Studio Code directly from Explorer.

---

## Why this exists

If you frequently hop between projects or need to pop a single file or folder into VS Code, a context-menu entry saves time—no more dragging paths into a terminal or opening Code first and browsing from there.

---

## What the script does

- Creates Windows registry keys for:
  - **File items**: right-click any file → “Open with VS Code”
  - **Folders / directory background**: right-click in a folder or on a folder → “Open with VS Code”
- Launches your installed VS Code with the clicked path as the working directory/target.
- Uses a single PowerShell script: `gen-vscode-reg.ps1`.

> Note: This repository is entirely PowerShell (no external dependencies).

---

## Requirements

- Windows 10/11
- Visual Studio Code installed and on disk (Stable or Insiders)
- PowerShell 5.1+ (Windows) or PowerShell 7+

---

## Install

> Run in a PowerShell **window with Administrator privileges** (right-click “Windows PowerShell” → Run as administrator).

```powershell
# 1) Clone or download the repo
git clone https://github.com/VideoGameRoulette/VSCodeContextMenu.git
cd VSCodeContextMenu

# 2) If your execution policy blocks local scripts, allow this session:
Set-ExecutionPolicy -Scope Process -ExecutionPolicy RemoteSigned

# 3) Execute the generator
.\gen-vscode-reg.ps1
```

After it runs, right-click any file or folder in File Explorer—you should see **Open with VS Code**.

---

## Uninstall / Remove the menu items

If you want to remove the entries, delete the added registry keys. Typical locations:

- `HKCU\Software\Classes\*\shell\VSCode`
- `HKCU\Software\Classes\Directory\shell\VSCode`
- `HKCU\Software\Classes\Directory\Background\shell\VSCode`

From an elevated PowerShell:

```powershell
Remove-Item -Path "HKCU:\Software\Classes\*\shell\VSCode" -Recurse -ErrorAction SilentlyContinue
Remove-Item -Path "HKCU:\Software\Classes\Directory\shell\VSCode" -Recurse -ErrorAction SilentlyContinue
Remove-Item -Path "HKCU:\Software\Classes\Directory\Background\shell\VSCode" -Recurse -ErrorAction SilentlyContinue
```

> If the script ships a built-in remove flag, prefer that. Otherwise, the commands above safely remove the common keys.

---

## Troubleshooting

- **Menu doesn’t appear**  
  - Close and re-open Explorer (or sign out/in). You can also restart Explorer from Task Manager.
  - Ensure you ran PowerShell **as Administrator**.
  - Verify VS Code is installed in the expected path (the command stored in the registry must point to a valid `Code.exe`).

- **Execution policy error**  
  - Use: `Set-ExecutionPolicy -Scope Process -ExecutionPolicy RemoteSigned` before running the script.

- **Insiders build**  
  - If you use VS Code Insiders (`Code - Insiders`), ensure the script points to that executable, or adjust the registry value to the Insiders path.

---

## How it works (high level)

The script writes shell commands under `HKCU\Software\Classes\…\shell\VSCode\command` so Windows knows which command to execute when you click the menu item. The command typically looks like:

```
"C:\Path\To\Code.exe" "%V"
```

- `"%V"` expands to the selected path (file, folder, or directory background).
- Separate keys are used for file, folder, and background contexts so the entry shows up consistently where you need it.

---

## Security & scope

- Keys are placed under **HKCU** (current user), so changes apply only to your profile.
- If you prefer system-wide entries, you can replicate the keys under **HKLM**, but that requires admin rights and affects all users.

---

## Development

- Single script: `gen-vscode-reg.ps1`. Feel free to open PRs for:
  - Auto-detecting Code vs. Code Insiders
  - Optional “Open with VS Code (Admin)” entry
  - Custom icons for the context menu
  - Silent/force modes and uninstall switch

Repo overview and file list are available on GitHub.

---

## License

MIT. See [`LICENSE`](LICENSE).

---

## Credits

Created by **VideoGameRoulette**. Repo: `VideoGameRoulette/VSCodeContextMenu`.

---

### Appendix: Manual .reg template (optional)

If you’d rather import a `.reg` file, you can adapt this template (update the `Code.exe` path as needed):

```reg
Windows Registry Editor Version 5.00

; Files
[HKEY_CURRENT_USER\Software\Classes\*\shell\VSCode]
@="Open with VS Code"
"Icon"="\"C:\\Program Files\\Microsoft VS Code\\Code.exe\",0"

[HKEY_CURRENT_USER\Software\Classes\*\shell\VSCode\command]
@="\"C:\\Program Files\\Microsoft VS Code\\Code.exe\" \"%1\""

; Folders
[HKEY_CURRENT_USER\Software\Classes\Directory\shell\VSCode]
@="Open with VS Code"
"Icon"="\"C:\\Program Files\\Microsoft VS Code\\Code.exe\",0"

[HKEY_CURRENT_USER\Software\Classes\Directory\shell\VSCode\command]
@="\"C:\\Program Files\\Microsoft VS Code\\Code.exe\" \"%1\""

; Background (empty space in a folder)
[HKEY_CURRENT_USER\Software\Classes\Directory\Background\shell\VSCode]
@="Open with VS Code"
"Icon"="\"C:\\Program Files\\Microsoft VS Code\\Code.exe\",0"

[HKEY_CURRENT_USER\Software\Classes\Directory\Background\shell\VSCode\command]
@="\"C:\\Program Files\\Microsoft VS Code\\Code.exe\" \"%V\""
```

> The PowerShell script in this repo automates the equivalent changes for you.
