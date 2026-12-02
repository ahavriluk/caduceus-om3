# Unofficial Video Sharpening Off - diagnostic alpha.2

**Experimental fork pre-release. Recorded-video behavior is unconfirmed. Not an upstream Caduceus release.**
Alpha.1 showed the checkbox but a tester reported no sharpening change in Natural, video dial mode, at
Sharpness +2. Alpha.2 is a diagnostic candidate, **not a claim that the video problem is fixed**.
Do not use it for important shoots. Firmware modification can damage or disable a camera; emulator tests
cannot establish camera safety. Installation and testing are voluntary and at your own risk.

## Changes

- Reads the published uncached, CRC-checked settings record rather than a CPU-local cached copy on each
  eligible gain call. This corrects a demonstrable state-read defect; whether it explains the recorded-video
  report remains unconfirmed.
- Adds bounded native gain diagnostics, enabled only after the first debug report when `OM3MOD/DEBUG.TXT`
  is present. Samples are stored in uncached, isolated memory with a non-waiting atomic lock.
  Busy samples are skipped. There are **no file writes or waits in the image worker**.
- The existing background debug-log writer includes cumulative samples, eligible/rejected requests, zeroed
  gains, invalid settings, request-class counts, the last request and the last eligible request. It also includes
  counts from the previous report, allowing a before/after-recording comparison.
- No request-class gate expansion: still-development and unknown classes remain stock in parameter tests.
  Diagnostics describe calls to this shared live-processing helper, **not proven encoded recording frames**.
- The camera version is **Caduceus: 0.40.3-s2** when the page has room for the line.
  `CADLOG.TXT` must say `Build: v0.40.3-s2 (video-sharpening-alpha.2; diagnostic)`.

## Download and generate the update

1. Download **caduceus-om3-video-sharpening-alpha.2.zip** from
   [this fork's alpha.2 release](https://github.com/ahavriluk/caduceus-om3/releases/tag/v0.40.3-video-sharpening-alpha.2).
   Extract the complete ZIP. Do not use alpha.1 or upstream's main-branch ZIP.
2. Read the included [installation guide](../../docs/INSTALL.md) and its precautions before deciding to test.
   Only the OM SYSTEM OM-3 and the exact supported official firmware 1.1 input are supported.
3. Use Python 3.8 or later. On Windows, double-click **Make SD card files (Windows).bat**. On macOS,
   right-click **Make SD card files (Mac).command** and choose Open. These launchers select alpha.2 explicitly.
   On Linux, run `python3 firmware/patch.py --release v0.40.3-video-sharpening-alpha.2`.
4. The patcher finds or obtains the official firmware from OM and verifies its checksum. A supplied file can be
   passed with `--stock PATH_TO_OFFICIAL_FILE`. No OM firmware is distributed in this release.
5. Check `SD card files/VERSION.txt` names `v0.40.3-video-sharpening-alpha.2` and the generated
   `DCOLYMP/E1479999.BIN` matches this release's `SHA256SUMS`. Keep the generated original
   `restore/E1479999.BIN` on your computer.
6. Only if you accept the risks, back up photos/settings, fully charge the battery and follow the installation
   guide. Put the update in `DCOLYMP/E1479999.BIN`, not the card root; do not interrupt the update. Remove it after
   installation. Code/labels are embedded; do not overwrite your existing film/settings files.

The inherited v0.40.3 viewfinder/start-up issue is not fixed by this candidate. Read
[If something goes wrong](../../docs/INSTALL.md#if-something-goes-wrong).

## Controlled recording test

Please begin with the same case that failed: **video dial mode, standard colour, Natural, Sharpness +2**.
Do not change resolution, frame rate, codec, exposure, white balance, focus, stabilisation or noise settings
between the clips. A tripod and a stationary detailed scene under stable light are recommended.

For each of **Stock A**, **Off**, **Stock B**, use a separate normal power-on so the counters start fresh:

1. On the computer, put the included `debug-log/DEBUG.TXT` (also a release asset) in the card's `OM3MOD` folder.
   Back up any existing `CADLOG.TXT`; the camera overwrites it.
2. Switch on, stay in video dial mode, and confirm the new version. Set the checkbox under
   **Custom menu > 4. Information > Camera Info Settings > Information 1 > Video Sharpening Off**:
   **unchecked for Stock A/B, checked for Off**. Exit the menu.
3. **Half-press and release the shutter without taking a photo**, then wait about five seconds. This enables the
   diagnostics and writes the baseline report. Do not change settings or half-press again before recording.
4. Record a roughly **10-15 second clip**, then stop recording with REC.
5. **Half-press and release the shutter again**, wait about five seconds for the background report, then switch
   off normally. Do not press the shutter again before collecting the log.
6. On the computer, copy `OM3MOD/CADLOG.TXT` as **Stock-A-CADLOG.txt**, **Off-CADLOG.txt** or
   **Stock-B-CADLOG.txt**, and keep the matching original video file. Repeat steps 2-6 for the next choice.

Please attach the three logs and provide the original clips, or a share link, in
[fork Discussion #2](https://github.com/ahavriluk/caduceus-om3/discussions/2). Include resolution, frame rate, codec,
picture mode/Log, normal Sharpness value, camera/lens firmware and whether live view visibly changes.
The logs contain settings and diagnostic counters, not footage.

If no log appears, or it lacks the **VIDEO SHARPENING (s2)** lines, report that and the version shown before doing
more tests. Do not assume no log means no sharpening. Stop testing if there are freezes, restarts or unusual behavior.
Remove `DEBUG.TXT` when finished; logging is diagnostic-only. A later standard-colour/Log or different-format test is
useful only after this initial case is understood. One working format does not establish global coverage.

## Reading the diagnostic summary

- `menu`: current published checkbox, **0 Stock / 1 Off / -1 invalid record**.
- `ready`: section-readiness word at report time. Zero samples with sections ready is evidence to investigate
  whether this helper is reached; it is not proof about the whole video pipeline.
- `samples`: captured helper calls since the first debug report this power-on. Busy captures are skipped, so
  these are sampled counters, not exact frame counts.
- `eligible`, `rejected`: whether the request passed the existing live-processing gate.
- `zeroed`: eligible samples where a valid Off setting caused the gain to be set to zero.
- `invalid record`: eligible samples that could not validate the published record; native gain was retained.
- `VS classes`: counts by class nibble **0 / 10 / 20 / 30 / 40 / other**, in hexadecimal. Development high-nibble
  requests are included in other.
- `VS last` / `VS eligible last`: request flags, native Sharpness input, setting read (**-2 means rejected before
  reading**), and **gain in/out**. When no corresponding sample exists the fields are zero; consult the counters.
- `VS previous report`: counts at the previous report. Their differences from the current counts bracket the
  recording interval **plus intervening live-view work**, not exclusively recorded frames.

If the hook is not reached or requests are rejected, the recording path/gate needs further tracing. If the
worker still cannot see Off, the settings handoff needs further investigation. If eligible gains become zero but
recorded clips remain unchanged, another path or later stage needs tracing. None is assumed solved.

## Disable or roll back

- Uncheck **Video Sharpening Off** to retain native gain for eligible requests. This does not remove diagnostic
  code; remove `DEBUG.TXT` and power-cycle to stop sampling.
- To generate upstream stable v0.40.3 instead, pass **`--release v0.40.3`** to either launcher, or run
  `python3 firmware/patch.py --release v0.40.3` from the extracted ZIP. Check `VERSION.txt`, then follow the
  installation guide for the generated update.
- To return to official firmware 1.1, use the generated `restore/E1479999.BIN` as the update in
  `DCOLYMP/E1479999.BIN`, following the same precautions.
- Normal firmware replacement is not a guaranteed recovery method for a non-booting camera.

The attached `TEST-RESULTS.txt` identifies the exact release commit and validation. `DOWNLOAD-SHA256SUMS.txt`
checks the downloadable assets; `SHA256SUMS` checks the locally generated firmware input/output.
No physical camera/card access, flashing or real recording was performed while preparing this release.
