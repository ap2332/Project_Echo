"""Pack the exported files and legal notices. Run from the repository root."""
import pathlib
import zipfile

Path = pathlib.Path
version = "1.3.14"
for os_name in ("Linux", "Windows"):
    folder = Path("exports/Project_Echo_Demo") / os_name
    archive = Path(f"../Project_Echo-{version}-{os_name.lower()}-x86_64.zip")
    program = "Project_Echo.exe" if os_name == "Windows" else "Project_Echo.x86_64"
    with zipfile.ZipFile(archive, 'w', zipfile.ZIP_DEFLATED, compresslevel=4) as z:
        for file in [program, "Project_Echo.pck"]:
            z.write(folder / file, file)
        for pattern in ["LICENSE*", "assets/fonts/*OFL.txt", "docs/licenses/*txt",
                        "reports/asset_manifest.json", "README.md", "docs/languages/*.md",
                        "screenshots/Menu.png", "CHANGELOG.md", "docs/BUILD.md"]:
            for path in sorted(Path().glob(pattern)):
                z.write(path)
    with zipfile.ZipFile(archive) as z:
        assert z.testzip() is None
        print(archive, archive.stat().st_size, flush=True)
