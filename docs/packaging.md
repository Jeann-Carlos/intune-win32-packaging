# Packaging a Win32 app for Intune

Intune delivers desktop apps as a `.intunewin` file: your installer and its
payload, wrapped and encrypted. The service runs your **install command** on
the device, decides whether the app is present with a **detection rule**, and
uses your **uninstall command** to remove it. Get those three right and almost
anything installs reliably.

## 1. Lay out the source folder

Put the installer and everything it needs in one folder, nothing else:

```
my-app/
  Setup.msi            # or Install.ps1, setup.exe, ...
  (payload files)
```

## 2. Wrap it

Download Microsoft's **Win32 Content Prep Tool** (`IntuneWinAppUtil.exe`) — it
is free from Microsoft and is intentionally **not** committed here. Then:

```powershell
.\scripts\Build-IntuneWin.ps1 -Source .\my-app -Setup Setup.msi -Output .\out
```

That produces `out\Setup.intunewin` to upload as a new Win32 app.

## 3. Install and uninstall commands

For an MSI you rarely need custom scripts, but wrapping msiexec yourself gives
you logging and clean exit codes:

```
Install:   powershell -NoProfile -ExecutionPolicy Bypass -File Install.ps1 -MsiPath Setup.msi
Uninstall: powershell -NoProfile -ExecutionPolicy Bypass -File Uninstall.ps1 -ProductCode {YOUR-GUID}
```

`Install.ps1` returns msiexec's own exit code. Treat `0`, `1641`, and `3010` as
success in the app's return-code mapping; `1641` and `3010` mean a reboot was
or will be required.

## 4. Detection

Detection answers one question: is the app already here? Options, cheapest
first:

- **MSI product code** — built into Intune; exact and simple when you ship an MSI.
- **File** — a known file exists at or above a version.
- **Registry** — a value under the uninstall keys. `scripts\Detect.ps1` does this
  and supports a minimum version.

A detection script signals "installed" by writing to STDOUT **and** exiting 0.
No output means "not installed", whatever the exit code. Keep it fast and
read-only.

## 5. Transforms (MST), when you must

Some MSIs need a transform to set public properties or suppress a prompt. Build
one with Orca or `WiVn`/`msitran`, keep it next to the MSI, and apply it in the
install command:

```
msiexec /i Setup.msi TRANSFORMS=Setup.mst /qn /norestart
```

Only ever set **public** properties this way. Never bake a password, key, or
token into a command line, a transform, or the package — they are recoverable
from the device.

## 6. Assignment notes

- Prefer **system** context unless the app genuinely must run per-user.
- Set return codes so `1641`/`3010` are "success, reboot"; map real failures to
  "failed" so retries and reporting work.
- Test detection on a machine where the app is *absent* and one where it is
  *present* before assigning broadly.
