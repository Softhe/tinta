# Windows installer

`tinta.iss` builds the fork's setup program with
[Inno Setup 6](https://jrsoftware.org/isinfo.php). It is not signed.

```pwsh
ISCC /DAppVersion=4.3.0 /DExePath=C:\path\to\tinta.exe packaging\installer\tinta.iss
```

- `ExePath` defaults to `build\Release\tinta.exe`. For a release, use the
  `tinta.exe` that the release workflow built.
- Output goes to `out\` as `Tinta_<version>_x64-setup.exe`; `/DOutDir=`
  changes that.
- It installs for the current user, in `%LOCALAPPDATA%\Programs\Tinta`,
  without administrator rights. Tinta offers to register file types on its
  first launch, as the portable build does.
- Uninstalling keeps settings and drafts in `%APPDATA%\Tinta`. It removes
  the file associations only when they open the installed copy.
