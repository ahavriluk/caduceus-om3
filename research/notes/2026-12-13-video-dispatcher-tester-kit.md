---
date: 2026-12-13
status: emulator
areas: [video, borders]
branch: feature/video-sharpening-toggle
---

## Earlier video dispatcher observer and complete local tester kit

The user requested everything a volunteer tester needs after alpha.1 / alpha.2 no-effect reports. This is a
local diagnostic handoff, not a public release or a claim that the video's sharpening is fixed.

### Why the observation moves earlier

The isolated native emulator harness now runs request construction, buffer-format propagation, dispatch and the
register-image writer. With controlled kind 0, flags 0x35 and Sharpness +2, format group 0x0400 takes the YC builder
and Off reaches the page as gain zero. Format group 0x0800 skips that builder and copies a prior native Stock gain
115 to the page. These are native configuration outputs on controlled source data, not captured camera recording
requests. The actual tester's active kind/format is still unknown. Direct YC calls in the old tests bypass this
decision, and the gain-hook-only diagnostics cannot describe calls that never enter it.

### New hook and memory rules

- `.hook_vd` at `0x60513115`, seven stock bytes `9252f006f84110`: `mov a0,a2`, `inc4 a2`, `mov (a2),a1`,
  `movbu (16,a1),d0`. Both readiness fallback and observed paths replay them, then use the linker-resolved
  `vd_back = 0x6051311c`; no displaced conditional branch or native processing is replaced.
- Section-1 `vd_gate` checks section-6 readiness. The old final-gain gate now uses dead d2 (the native return
  restores it) instead of spilling d0, freeing four bytes. Section 1 stays within its existing 1744-byte limit;
  no loader-end or capacity-limit expansion. New observer code/data is in `.ext11`, already-loaded section 6.
- The observer uses stack-local fields and isolated uncached state under a non-waiting atomic bit lock. It
  observes whenever section 6 is ready, not only after DEBUG.TXT. No waits, allocation, file operations or flash
  writes in image processing. Busy samples are skipped.
- Sixteen bins key on kind/format/flags/context-key/setting. Full tables count overflow and preserve the last
  sample. Capture request+16/+14 and context+48; read format+36 only for kind 0/15/3 where the native switch
  uses it (others: FFFFFFFF). Do not dereference an unknown kind's output payload.
  Read Sharpness+1724 only for known kind 0/15 layouts;
  other kinds report -128 (unknown). A null output pointer reports incoming O+8 as FFFFFFFF.
- The route is decoded from the stock switch inputs, not a separate encoded-frame identity. Incoming O+8 is
  before dispatch, not final gain. Native dispatch remains unchanged; do not broaden the gain gate blindly.
- The report snapshots state before formatting; no lock is held during string formatting or file operations.
  Put dispatch and gain summaries before optional event history so long logs do not lose their main evidence.

### Delivery

Local version `v0.41.1-video-trace-alpha.3`, camera `0.41.1-s3`. This is based on the parent-synchronized v0.41.1
source and thus also includes upstream changes, not merely a reflash of alpha.2.

The manifest explicitly opts into `debug_log`; only those diagnostic packages require DEBUG.TXT and TESTING.txt
and copy the marker into generated OM3MOD automatically. Existing releases do not turn logging on implicitly.
Missing marker/instructions are refused before output creation. The generated card README is the tester
procedure. Launchers select this candidate, while explicit `--release v0.41.1` provides upstream rollback.

The handoff ZIP contains patch/source/instructions/checksums only. The tester obtains the verified official input
and generates the update and original restore copy locally. No OM firmware, decoded block or emulator card image
is distributed. The candidate's generated, open-source CODE.BIN is paired with its update as upstream requires;
the kit does not include films to overwrite the tester's own data. Rollback uses that version's own CODE.BIN.
No physical card/camera access, flashing, public post, push or release is included in this task.

### Verification

Focused controls compare the original dispatcher prefix against the observer at actual native handler entries,
including both YC/non-YC formats, native no-work, kind 3 variants, kinds 4/10, not-ready and busy cases.
They compare all relevant registers, stack and processing output, exact diagnostic fields, startup samples and
the card log. Full-table overflow is a separate control. The original new-test run correctly rejected an
incorrect literal-jump displacement; a linker symbol fixes the resume target instead of weakening the assertions.
The package unit tests cover explicit marker inclusion, no implicit logging in older releases, and missing-file refusal.

Final build/source hashes, complete suite results, package reproduction and extraction checks are supplied in
the local handoff's TEST-RESULTS.txt. None proves actual video pixels, timing, all-format coverage or camera safety.

### Full-suite follow-up

The initial complete run was not green: 340 of 345 passed. Two Film Roll tests exposed a source-sync layout
regression: `ic_get` was at `0x60f4b42c`, so its five-byte runtime patch crossed a 16-byte instruction-cache line.
The card loader correctly refused it with status 3, disabling the end-of-roll slip. The unchanged parent
installs that hook and shows the slip in the same emulator. Align `ic_get` to 16 bytes and reject unsafe
alignment at build time; keep the loader's safety check and the existing functional tests unchanged.
The grain-tile (600 s) and shading (300 s) model checks also time out on an isolated, unchanged parent build,
with one worker; they are not green results and are not classified as feature passes.

The old Border test counted all native picture-mode reads and expected exactly 26; the candidate gave 27.
Caller traces of parent, synchronized fork, diagnostic and aligned builds show the same native caller
`0x61234be1`, with identical counts under that trace. That total mixes stock shooting-screen polling with
the behavior under test. Label the Border helper's own optional picture-mode call `bl_gv_pm` and require
exactly zero executions when all Borders are off. This directly tests the no-extra-read contract rather
than a fixed total of unrelated camera polls; no Border processing logic changes.

Do not treat the initial run as a full-suite pass or distribute its candidate. The corrected candidate passes
all 20 follow-up checks: the failed functional cases, the dispatcher/gain/menu/logger controls, the patch
audit and every static build check. A positive control enables a Border and confirms that the new direct
call-site assertion catches the extra picture-mode read. The 26 Python tests pass again.
The complete 345-case suite was not rerun after this alignment-only firmware follow-up. Its initial
340-pass/5-failure result and the two independently reproduced parent timeouts must remain explicit in
the handoff; do not create a green full-suite pass record or claim 345 final-build passes.
