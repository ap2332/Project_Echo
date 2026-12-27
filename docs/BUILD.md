# Build and test

Use Godot 4.8 stable and its matching standard export templates. Work from the root of a clean checkout. These commands use Bash.

## Reopen and verify

```sh
godot --headless --import
tools/testing/run_checks.sh
godot --resolution 1920x1080 --script tests/field_review.gd -- --skip-presets
godot --resolution 960x540 --script tests/preset_review.gd -- 0 1 2
godot --resolution 960x540 --script tests/preset_review.gd -- 3
godot --resolution 1920x1080 --script tests/beam.gd
python3 tools/testing/measure.py
```

The screen captures and measurement need a graphical display. The review replaces the generated PNG files. The measurement uses psutil. It measures 600 seconds after the warm-up frames. Use an idle computer. A software Vulkan driver can take several seconds to render one frame.

## Rebuild the site

Keep a copy of manual edits. The generator replaces the generated site, default input map, geometry, materials, atlas and light data. It does not append nodes. The seed is 4803. The baked scene stores metres in a Y-up coordinate system.

```sh
python3 -m venv .venv
source .venv/bin/activate
python3 -m pip install -r tools/build/requirements.txt
python3 tools/build/build_project.py --seed 4803 --rays 48
```

Use Python 3.12. The optional `--models` switch requires Blender 4.3.2. It also replaces the generated Blender files and GLB models. Use Blender scripts to reproduce the component shapes. The two source collections use a common origin so that each object has a useful local pivot. Isolate one object at a time in Blender.

The site compiler traces diffuse sky rays against the static shell and furniture proxies. It writes irradiance charts with padding. Godot assigns these charts to the second UV set through LightmapGIData. For a geometry change, repeat the bake. The graphical assembly step needs a real rendering backend to save MultiMesh transforms. Keep text resource conversion off for headless export. This preserves the Image references in the lightmap array.

All game assets are present. Use `python3 tools/validation/manifest.py` to verify the scans. The optional `tools/import/fetch_assets.py` downloads the selected CC0 originals. The Foley cutter documents the source edits. The private generation files are not part of the repository. The finished sounds are in `assets/audio`.

## Export

```sh
mkdir -p exports/Project_Echo_Demo/{Linux,Windows}
godot --headless --export-release Linux
godot --headless --export-release Windows
```

Include the PCK, the platform executable and all license notices. The Windows executable is unsigned.

## Record the guided walk

```sh
godot --resolution 1280x720 --audio-driver Dummy --disable-vsync --fixed-fps 24 --write-movie exports/walk.avi --script tests/walkthrough.gd
ffmpeg -ss 0.125 -i exports/walk.avi -t 18 -c:v libx264 -pix_fmt yuv420p -crf 17 -c:a aac -movflags +faststart exports/walk.mp4
```

The recorder drives the game at a fixed time step. Playback speed does not measure real-time performance.

## Compare camera and lighting changes

Create a separate checkout at tag `v1.0.0`. Copy `tests/optics.gd` to its tests folder. Import the checkout with Godot 4.8. Run the first command there. Copy the resulting 22 baseline PNGs from `screenshots/optics/` into the same folder in your current checkout. Run the last two commands in your current checkout.

```sh
godot --resolution 960x540 --audio-driver Dummy --disable-vsync --script tests/optics.gd -- baseline
godot --resolution 960x540 --audio-driver Dummy --disable-vsync --script tests/optics.gd
python3 tools/visual_analysis/compare.py
```

The comparison uses Pillow and NumPy. Use a clean preferences file. The test selects Low with native scaling, SSAO and fixed exposure. Each version uses its own lighting and materials. The final movement exercise enables exposure control. Check the log for gain and camera motion. The comparison does not measure frame rate.

## Capture the 1.2.0 review

Use a fresh settings profile. Run this command from the project directory with a display.

```sh
godot --resolution 1280x720 --audio-driver Dummy --disable-vsync --script tests/field12.gd
```

Check the 26 PNG files in `screenshots/field12/`. Each pair shows the same camera position with the lens off and on. See [the review](../reports/field12.md) for the settings.

## Record the EC-7 audio test

Use the default controls and a fresh settings profile. Start at low volume. The recording contains brief flashes.

```sh
godot --resolution 1280x720 --audio-driver Dummy --disable-vsync --fixed-fps 24 --write-movie exports/acoustics.avi --script tests/sound_demo.gd
ffmpeg -i exports/acoustics.avi -t 7.5 -c:v libx264 -crf 17 -pix_fmt yuv420p -c:a aac -b:a 192k -movflags +faststart screenshots/Acoustics.mp4
```

Check for six reports. The first two occur outside. The next two occur on the stairs. The last two occur at the workbench.
