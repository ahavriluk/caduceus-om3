---
date: 2026-12-13
status: record
areas: [video]
branch: feature/video-sharpening-toggle
---

## Fork video sharpening: parent synchronization and preserved experimental record

The fork's feature branch incorporates parent `main` at `1cd88a1` (v0.41.1 source). This is a source sync,
not a new camera release. Keep the published alpha.1 / alpha.2 tags, manifests and assets immutable.
`firmware/VERSION` identifies the working branch as `v0.41.1-s2 (upstream sync; diagnostic; unreleased)`.
The launchers still select the published `v0.40.3-video-sharpening-alpha.2` explicitly; they do not package
this synchronized source by default. `main` is not changed by this sync.

### Integration

- Keep the global setting `0x7d60` in bit 0 of the existing Screen Info record's spare word at +36.
  Parent's 18 display items, including Remaining Movie Time, stay intact. The global checkbox is now the
  23rd Information 1 row, not alpha.2's 22nd.
- Move the custom title string ID from `0x7f75` to `0x7f8d`: parent uses `0x7f75` for Peaking, and Channel Swap
  ends at `0x7f8c`. Keep all three string handlers and their menu features.
- Preserve the exact six-byte final-gain hook at `0x60513db7`, its section-readiness gate, uncached published
  settings snapshot and diagnostic report. Parent now fills `.ext15`; place the fork's section-6 helper/data and
  rebuilt Information-page lists in the free, checked `.ext11` reserve. No loader-end or capacity-limit expansion.
- Merge upstream regression runners with the fork's native gain/menu tests; do not replace either registry.
- Use parent's portable-Python launchers with the fork's explicit alpha.2 selection. The Windows bootstrap
  uses standard download/hash/extract cmdlets without an execution-policy bypass.
- Parent retired `research/NOTES.md`; this entry preserves the fork record below. The original full entries
  remain in the alpha.2 source history at commit `9effe209`.

### Preserved fork history and limits

- 2026-11-27: implemented a global, default-Stock Video Sharpening Off checkbox, separate from films and display
  masks. Native parameter tests zeroed gain for supported live classes and kept tested still/unknown outputs
  unchanged. Live view, including photo live view, is allowed to change.
- Alpha.1 at `29ffd81` passed 132 emulator checks. Its locally generated package hash is
  `25d3ff8e6079e1ad9de74453b6fcbfd9717b344075fd4e7e8731d470ae5a2722`.
  A tester reported no effect in standard colours, Natural, video dial, Sharpness +2.
- A local-settings-versus-published-record discrepancy was reproduced with synthetic native calls. The correction
  reads a CRC-checked snapshot of the uncached record on each eligible gain call rather than cached `si_ram`.
  This proved a state-read contract defect, not the cause of the camera's unchanged video.
- Diagnostic alpha.2 at `9effe209` passed 133 full-suite checks. Its locally generated package hash is
  `3c3f7f2d8a01e9a0ca029e5af5c95b655312d89fabd1d2d8de7fc61070e57ae7`.
  It samples request flags/classes, Sharpness, the setting and native/output gain into isolated uncached storage
  under a non-waiting atomic lock. The existing background logger formats the report; no image-worker file writes
  or waits. Busy samples are skipped; shared live-view samples are not proof of accepted recording frames.
- A second tester report still found no effect and no debug text file. The published package includes
  `debug-log/DEBUG.TXT` and a separate marker asset, but the patcher does not copy it to generated card files.
  `DEBUG.TXT` is an input switch, `CADLOG.TXT` the output. The emulator creates the marker on its card, so tests
  do not prove that the real tester enabled logging. The override itself is independent of logging.
- No tester diagnostic log, exact recording request provenance or working recorded-video Off result has been
  established. Full format coverage, saved-image fidelity, timing and camera safety remain unverified.

Original implementation details and the exact six-byte anchor are in
[alpha.2's archived notebook](https://github.com/ahavriluk/caduceus-om3/blob/9effe209cd82ca3d88fad67e316d1f3c0b887885/research/NOTES.md).
The tester thread is [fork Discussion #2](https://github.com/ahavriluk/caduceus-om3/discussions/2).
