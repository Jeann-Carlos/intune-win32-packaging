# Intune Win32 Packaging

A clean, reusable template for shipping desktop (Win32) apps through Microsoft
Intune: wrap an installer into a `.intunewin`, install it with proper logging
and exit codes, and detect it reliably. It includes a self-contained sample so
you can rehearse the full install → detect → uninstall loop without any real
installer.

This is a generic starting point built from scratch. It ships no vendor
installers and contains no organization-specific configuration — you supply
your own app and values.

## What's here

```
scripts/Build-IntuneWin.ps1   wrap a source folder into a .intunewin
scripts/Install.ps1           silent MSI install with logging + real exit codes
scripts/Uninstall.ps1         silent MSI uninstall by product code
scripts/Detect.ps1            registry-based detection with an optional min version
sample-app/                   a fake "app" (marker file + registry entry) to test the loop
docs/packaging.md             the end-to-end guide: wrap, commands, detection, MST, assignment
```

## Try the loop (no installer needed)

The sample "installs" by writing a marker file and a registry entry, so you can
see each phase work on your own machine (the registry writes need an elevated
PowerShell):

```powershell
.\sample-app\Install.ps1     # install
.\sample-app\Detect.ps1      # prints "Hello Tool present" and exits 0
.\sample-app\Uninstall.ps1   # remove
```

Then package the sample the way Intune would:

```powershell
.\scripts\Build-IntuneWin.ps1 -Source .\sample-app -Setup Install.ps1 -Output .\out
```

(`Build-IntuneWin.ps1` needs Microsoft's `IntuneWinAppUtil.exe`, which you
download separately — see [docs/packaging.md](docs/packaging.md).)

## Using it for a real app

1. Replace `sample-app/` with your installer and payload.
2. Wrap it with `Build-IntuneWin.ps1`.
3. In the Intune app, set the install and uninstall commands (see the guide),
   a detection rule, and return-code mappings.
4. Test detection on a clean machine and an installed machine before assigning.

Full details, including transforms and assignment tips, are in
[docs/packaging.md](docs/packaging.md).

## A note on what not to commit

The `.gitignore` deliberately excludes `*.msi`, `*.exe`, `*.mst`, `*.crt`, and
`*.intunewin`. Do not commit vendor installers (they are not yours to
redistribute) or certificates, and never put a secret into an install command,
a transform, or the package — anything in a Win32 package is recoverable from
the device.

## License

Released under the MIT license. See [`LICENSE`](LICENSE).
