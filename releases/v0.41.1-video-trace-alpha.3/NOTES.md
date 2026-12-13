# Video dispatcher trace alpha.3 - local diagnostic test kit

**Unofficial, camera-unvalidated. Not a confirmed sharpening fix.**
Read [TESTING.txt](TESTING.txt) before installing or volunteering to test.

This local candidate is based on the fork's parent-synchronized v0.41.1 source, not a reissue of alpha.2.
It adds observation at the native dispatcher before the alternative routes diverge. The existing gain override
and class filter remain unchanged. No real camera access, card write or flashing is part of kit preparation.

## What is captured

- Exact request kind (+16), format (+36), flags (+14), context key (+48), the published checkbox and the
  incoming packed word O+8. Format is read only where the native switch reads it (kind 0/15/3); other kinds report
  FFFFFFFF (unknown). Native Sharpness (+1724) is read only for known kind 0/15 layouts; others report -128.
  Unknown kinds also leave incoming O+8 unknown rather than dereferencing a payload the native switch does not use.
- The destination decoded from the stock dispatcher's kind/format switch, counters and up to 16 distinct
  kind/format/flags/key/setting combinations. The last sample is retained even on table overflow.
- Calls after section 6 is available but before the first DEBUG.TXT report are included. Busy samples are skipped
  under a non-waiting atomic lock. No file writes, allocation or waits in image processing.
- The current and prior report's sample counts. The existing narrower gain hook reports its own gain in/out.

The seven-byte hook at `0x60513115` replaces only `9252f006f84110`, replays those instructions and resumes at
`0x6051311c`. A section-1 readiness gate stays native until section 6 is loaded. The old final-gain gate now uses
dead d2 (restored by its native return), freeing exactly four section-1 bytes for the new gate; no code-space
limit or loader end is extended. New code/state uses already-proven section-6 `.ext11` reserve.

The observer does **not** broaden request eligibility, switch the native route, claim an accepted recording frame,
or force a gain on bypassed paths. A decoded route describes the native branch decision on those inputs, not an
independently captured encoded-frame identity. O+8 here is **before** dispatch, not the final ISP gain.

## Package

- Launchers explicitly select `v0.41.1-video-trace-alpha.3`; camera short version `0.41.1-s3`.
- The manifest's diagnostic-only `debug_log` opt-in causes the patcher to include `OM3MOD/DEBUG.TXT`
  automatically and put the complete procedure in generated `README.txt`. Missing marker/instructions are refused.
  Existing releases do not enable logging implicitly.
- The ZIP contains source, patch, checksums and instructions. No original/decoded OM firmware, prebuilt update
  package or emulator card image is distributed. The tester generates the update from their verified official input.
- Original firmware and version metadata stay in **Keep on your computer**, separate from the card files.
  The procedure includes logging preflight, three short matched clips, separate logs and rollback.
- The generated `OM3MOD/CODE.BIN` is the candidate build's matching card-side code, paired with the firmware.
  It does not replace film data. Rollback must copy the selected version's CODE.BIN too.

## Validation and limitations

See the kit's `TEST-RESULTS.txt` for exact source/build hashes, emulator results and extraction/reproduction checks.
Emulator checks must compare native dispatch destinations, register state and output with the original prefix,
including bypass, no-work, pre-ready and busy cases; a passing test must not be interpreted as a working video-Off fix.
Actual image output, performance on hardware, every-format coverage and camera safety remain unverified.

This is a prepared local handoff only. The alpha.1 / alpha.2 public tags/assets are unchanged.
