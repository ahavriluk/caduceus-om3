# Unofficial Video Sharpening Off - alpha.1

**Experimental pre-release from the ahavriluk fork. Not camera-tested. Not an upstream Caduceus release.**
Do not use it for important shoots. Firmware modification can damage or disable a camera; passing emulator
tests does not establish camera safety. Installation and testing are voluntary and at your own risk.

Upstream Caduceus remains photo-focused. Its maintainer declined to merge this feature and welcomed independent
work on a fork ([PR #121](https://github.com/androidfanman/caduceus-om3/pull/121)). Please do not treat this release
as upstream support for video.

## What this test version changes

Based on Caduceus v0.40.3, with a global **Video Sharpening Off** checkbox:

**Custom menu > 4. Information > Camera Info Settings > Information 1 > Video Sharpening Off** (last row).

- **Unchecked = Stock**, the initial default.
- **Checked = Off**. Sets the final YC sharpening gain to zero for supported live-processing request classes,
  after native gain-table selection. It is not just setting the ordinary Sharpness slider to -7.
- Video and live view share processing, so **live view, including photo live view, may also change**.
- The choice is global, independent of films, COLOR profiles and Information-page visibility masks.
- It is retained across power-off using the existing settings record and native save mechanism.
- Stock restores the native gain computation. Tested saved-still and unknown request classes remain unchanged.

This is intended to provide video sharpening Off, but **actual recorded-video results, coverage of all recording
formats, saved-photo fidelity, performance and camera safety remain unverified**. Zeroing this gain is not proof
that every sharpening stage is disabled or that the result matches the E-P7.

The camera's Firmware Version page shows **Caduceus: 0.40.3-s1** when there is room for the line. The debug log
identifies it as `v0.40.3-s1 (video-sharpening-alpha.1; unofficial)`.

## Download and make the update on your computer

1. Download **caduceus-om3-video-sharpening-alpha.1.zip** from
   [this fork's alpha.1 release](https://github.com/ahavriluk/caduceus-om3/releases/tag/v0.40.3-video-sharpening-alpha.1),
   not the upstream main-branch ZIP. Extract the entire archive.
2. Read this file and the included [installation guide](../../docs/INSTALL.md), including its safety warnings.
   **Only the OM SYSTEM OM-3 and the exact supported official firmware 1.1 input are supported.**
3. Use Python 3.8 or later. On Windows, double-click **Make SD card files (Windows).bat**. On macOS,
   right-click **Make SD card files (Mac).command** and choose Open. These launchers explicitly select this alpha.
   On Linux, run `python3 firmware/patch.py --release v0.40.3-video-sharpening-alpha.1`.
4. The patcher looks for the official `OLY_E_147_1100_0000_0000.BIN` beside the project, in `firmware/` or in
   Downloads; otherwise it asks OM's own server. It checks the input's SHA-256 and refuses another input.
   To supply a file explicitly, use
   `python3 firmware/patch.py --release v0.40.3-video-sharpening-alpha.1 --stock PATH_TO_OFFICIAL_FILE`.
5. After **Done**, check `SD card files/VERSION.txt`: it must name `v0.40.3-video-sharpening-alpha.1`.
   The generated update must match `DCOLYMP/E1479999.BIN` in this release's `SHA256SUMS`.
   Keep `SD card files/restore/E1479999.BIN`, the original official firmware, on your computer.

No OM firmware or prebuilt camera update is distributed in this release. The archive contains source, the patch
and the patcher; the update is generated on each tester's computer. Existing film files are not needed to test
this toggle; do not overwrite your films or saved settings with unrelated release assets.

**Only if you accept the risks:** back up photos/settings, fully charge the battery and follow the installation
guide's card-copy and update procedure. The update belongs in `DCOLYMP/E1479999.BIN`, never the card root. Do not
interrupt an update. This release's GUIDES, LABELS and TONES are built into the firmware; no matching external
code files need to be copied. Remove the update from the card after installation as described in the guide.

The inherited v0.40.3 base has a documented viewfinder/start-up issue ([upstream #124](https://github.com/androidfanman/caduceus-om3/issues/124)).
This alpha does not fix it. Read [If something goes wrong](../../docs/INSTALL.md#if-something-goes-wrong).

## Suggested volunteer checks

- Confirm the version, start with the checkbox unchecked and verify normal operation.
- Record matching Stock / Off / Stock clips with the camera fixed, the same scene and unchanged exposure,
  focus, white balance, picture mode and noise/sharpness settings. Compare recorded files, not only live view.
- Check the recording modes you actually use, including standard colour or Log where available. Report the exact
  resolution, frame rate, codec, picture mode and normal Sharpness value; no format is assumed proven.
- Confirm Off survives a normal power-off and Stock survives after switching it back.
- Check photo and video live view, still capture and playback for regressions. Saved-photo preservation is
  currently supported by parameter-level tests, not real-image comparison.
- Stop testing if there are freezes, restarts or unexpected behavior. Keep the original clips when reporting
  results, along with this release name, the camera/lens firmware versions and the steps to reproduce.

## Turn it off or return to an earlier firmware

- To stop the override without reflashing, **uncheck Video Sharpening Off**.
- To return to upstream Caduceus v0.40.3, from the extracted archive run
  `python3 firmware/patch.py --release v0.40.3` (Windows: `py -3` can replace `python3`).
  Check `VERSION.txt` says v0.40.3, then follow the installation guide for that generated update.
  The alpha launchers accept `--release v0.40.3` too.
- To return to official OM-3 firmware 1.1, use the generated `restore/E1479999.BIN` as the update in
  `DCOLYMP/E1479999.BIN`, following the same update precautions.
- These are normal firmware-replacement procedures, **not a guaranteed recovery method for a non-booting camera**.
  Merely unchecking the checkbox does not remove this alpha's firmware changes.

## Validation evidence

The release's attached `TEST-RESULTS.txt` identifies the exact tagged commit, source/build hashes, full emulator
suite results and package-reproduction checks. `DOWNLOAD-SHA256SUMS.txt` checks the downloadable assets;
`SHA256SUMS` checks the locally generated firmware input/output.

Emulator coverage includes the native checkbox and persistence, Stock versus original unhooked output,
supported-request gain suppression, tested still/unknown-request preservation, readiness, corrupt settings,
rejected setter inputs, hook boundaries, loaded code space and the patch audit.
**No real recording, physical camera/card access or flashing was performed to prepare this release.**
