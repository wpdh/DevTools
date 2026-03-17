# Setup-DevTools

A PowerShell script that installs the minimal requirements for your local dev environment. It checks whether **VS Code** and **Git** are installed, installs anything that's missing via winget (user-scoped, no admin needed), and makes sure your Git identity is configured.

## What it does

1. Checks if `code` and `git` are installed.
2. Installs missing tools using `winget install --scope user`.
3. If `user.name` or `user.email` aren't set in your global Git config, prompts you to enter them.

## Usage

Download the script and run it from PowerShell:

```powershell
pwsh -ExecutionPolicy Bypass -File "$env:USERPROFILE\Downloads\Setup-DevTools.ps1"
```

That's it, try to run the script and if you run into errors, check the dependencies below and try again.

## Dependencies

These are typically pre-installed on our Windows 11 devices. If for some reason they're not on your machine:

- **PowerShell 7+** — grab the latest release from [github.com/PowerShell/PowerShell/releases](https://github.com/PowerShell/PowerShell/releases)
- **winget (App Installer)** — install from the [Microsoft Store](https://apps.microsoft.com/detail/9nblggh4nns1)
