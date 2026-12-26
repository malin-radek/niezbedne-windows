# Niezbedne Windows

Windows 10/11, per-user installation. No administrator or winget required.

## Install / update

```powershell
git pull
.\install.cmd
```

First clone the repository. Each directory in modules containing install.ps1 is installed on every run. Only trusted modules should be added. ExecutionPolicy Bypass is process-local; no system policy is changed.

## Clipboard

Right-click folder background or desktop (Windows 11: Show more options), select Zapisz schowek do pliku. Saves images as PNG or text as UTF-8 TXT, with unique timestamp names. Requests inline rename through Explorer SelectItem flags. Desktop may open an Explorer window instead. Rename behavior depends on Explorer and has not been tested on Windows. Enter accepts the name, Escape cancels rename, typing replaces selected basename when rename is active.

Installed scripts live under %LOCALAPPDATA%\NiezbedneWindows. Registry entries are under HKCU\Software\Classes. Re-running install replaces scripts and updates entries. Removed modules are not automatically uninstalled.
