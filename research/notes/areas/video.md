---
area: video
through: 2026-12-13
---

# Video and Stills & Quick (S&Q)

Upstream's looks and films apply to photos only. Its video and S&Q keep no films put back, split toning, curves or
Glow. This fork separately retains an experimental global sharpening override and diagnostics; recorded-video
Off remains unconfirmed. A movie started from the photo switch position also looked stock in the older camera test,
for a reason not known.

## Now
- Local dispatcher-trace alpha.3 observes kind/format/flags before route selection and includes pre-log samples; it is a diagnostic kit, not a confirmed video fix (emulator, [tester kit](../2026-12-13-video-dispatcher-tester-kit.md)).
- This fork's source sync retains the diagnostic sharpening experiment; alpha.1 and alpha.2 both received no-effect camera reports, so neither is a proven recorded-video Off fix (record, [fork sync](../2026-12-13-fork-video-sharpening-upstream-sync.md)).
- In video and S&Q, nothing puts films back at the first half-press. Fixed in VF1 and VF2 (camera-tested, [video freeze](../2026-11-15-video-freeze-at-the-first-half-press-in-video.md)).
- `rc_go` does no film work while `ss_photo` is 0. A dial turn or Recall made in video is done at the next photo look (emulator, [video freeze](../2026-11-15-video-freeze-at-the-first-half-press-in-video.md)).
- Photo after video, and photo to video to photo while on, keep the film with its photos looking right (camera-tested, [video freeze](../2026-11-15-video-freeze-at-the-first-half-press-in-video.md)).
- `st_run` calls `mx_photo` right after the COLOR key gate, so video and S&Q leave the tone tables stock. Split toning, Tone Balance and RGB curves are photos only (camera-tested, [#68](../2026-11-16-68-our-looks-for-photos-only-video-and-s-q.md)).
- `s_lv` (live view and movie request flags) calls `mx_photo` first, so video and S&Q get no Glow or Art Effect flag (camera-tested, [#68](../2026-11-16-68-our-looks-for-photos-only-video-and-s-q.md)).
- Colour Mix was already `mx_photo`-gated. Grain and halation are stills only (analysis, [#68](../2026-11-16-68-our-looks-for-photos-only-video-and-s-q.md)).
- A movie started with a button mapped to recording while the switch is at photo (mode code 0, switch 2) also looked stock (camera-tested, [#68](../2026-11-16-68-our-looks-for-photos-only-video-and-s-q.md)).
- A video clip can still show dark corners from the film's own camera settings, which are left to video (camera-tested, [#72](../2026-11-16-72-scrolling-the-films-in-the-picture-mode.md)).
- Mode code 10 means video and S&Q in om-emu. On the camera B reads code 0 and the switch gives photo, so B keeps its looks (analysis, [#68](../2026-11-16-68-our-looks-for-photos-only-video-and-s-q.md)).

## Code and addresses
| What | Where | Status | Entry |
|---|---|---|---|
| Earlier diagnostic-only dispatcher observer | dispatchtrace.s, hook `0x60513115`, resume `0x6051311c` | emulator; decoded route is not encoded-frame identity | [tester kit](../2026-12-13-video-dispatcher-tester-kit.md) |
| Fork global sharpening hook and published-settings reader | videosharp.s, hook `0x60513db7`; setting `0x7d60` | emulator only; video result unconfirmed | [fork sync](../2026-12-13-fork-video-sharpening-upstream-sync.md) |
| `ss_post` leaves nothing for `rc_put` in video and S&Q | firmware/src/editor.s | camera-tested | [video freeze](../2026-11-15-video-freeze-at-the-first-half-press-in-video.md) |
| `ss_mvp`, the video branches of `ss_pre`, `ss_post` and `ss_phv` | removed | camera-tested | [video freeze](../2026-11-15-video-freeze-at-the-first-half-press-in-video.md) |
| `ss_photo` (video test, MC_B check) | editor.s | camera-tested | [#68](../2026-11-16-68-our-looks-for-photos-only-video-and-s-q.md) |
| `mx_photo` (no MC_B check) | editor.s | camera-tested | [#68](../2026-11-16-68-our-looks-for-photos-only-video-and-s-q.md) |
| `st_run` gate | after the COLOR key gate | camera-tested | [#68](../2026-11-16-68-our-looks-for-photos-only-video-and-s-q.md) |
| `s_lv6` (body of `s_lv`) | .ext11, moved because `.ext2` was 7 B short | camera-tested | [#68](../2026-11-16-68-our-looks-for-photos-only-video-and-s-q.md) |
| Test `video-keeps-the-stock-tables` | tools/test/emu_test.py | emulator | [#68](../2026-11-16-68-our-looks-for-photos-only-video-and-s-q.md) |

## Rules and dead ends
- Keep films out of video. Putting them back is the path behind #53 (the first half-press in video freezes live view while the overlay updates). Writes at the photo-to-video switch are what to avoid ([#68](../2026-11-16-68-our-looks-for-photos-only-video-and-s-q.md)).
- VF1 alone was not enough. `cm_go` still ran in video with the dial on C1..C5 and a Recall still put films back, so `rc_go` was gated too ([video freeze](../2026-11-15-video-freeze-at-the-first-half-press-in-video.md)).
- om-emu cannot show the #53 freeze, because its video boot puts back no films on either build. Only the camera shows it ([video freeze](../2026-11-15-video-freeze-at-the-first-half-press-in-video.md)).
- The v0.24-era changelog line "Movies recorded with such a look get the effect too" no longer holds ([#68](../2026-11-16-68-our-looks-for-photos-only-video-and-s-q.md)).
- om-emu needs the movie switch set, because it reads an unset switch as photo ([v0.30 test 8](../2026-11-15-v0-30-test-8-issue-54-fixed-on-the-merged.md)).
- The Glow gate has no om-emu test, because the live view request path is camera-only ([#68](../2026-11-16-68-our-looks-for-photos-only-video-and-s-q.md)).

## Open
- Capture real startup/recording dispatcher metadata with alpha.3 and compare it with the local native route/write trace; a missing gain-hook hit alone cannot identify the active route (emulator, [tester kit](../2026-12-13-video-dispatcher-tester-kit.md)).
- Obtain a real alpha.2 CADLOG after enabling DEBUG.TXT, distinguish hook/gate/setting/other-stage causes, and verify recorded output; no synthetic native-call result substitutes for this (record, [fork sync](../2026-12-13-fork-video-sharpening-upstream-sync.md)).
- Why a movie started from the photo position gets no look is not known. The camera may change the mode code while recording, or the frames may not reach `st_run` / `s_lv6` as a COLOR job. That is a guess, and no recording flag is needed for now ([#68](../2026-11-16-68-our-looks-for-photos-only-video-and-s-q.md)).
- B reads code 0 on the camera and 62 in om-emu, so om-emu would count B as video in `mx_photo` (analysis, [#68](../2026-11-16-68-our-looks-for-photos-only-video-and-s-q.md)).

## History
- `2026-11-15` #53 found: films put back at an early half-press in video freeze live view. VF1 and VF2 fix it, tested on a contributor's camera ([video freeze](../2026-11-15-video-freeze-at-the-first-half-press-in-video.md)).
- `2026-11-16` #68: split toning, curves and Glow no longer reach video or S&Q. Camera-tested on `feature/dial-label-per-page` ([#68](../2026-11-16-68-our-looks-for-photos-only-video-and-s-q.md)).
- `2026-11-17` v0.30.4 test 5 camera check: the movie clip shows no split toning, curve or Glow, the S&Q clip is stock ([#72](../2026-11-16-72-scrolling-the-films-in-the-picture-mode.md)).
- `2026-12-13` Preserve the fork's prior experiments and negative camera feedback while merging v0.41.1 source; no new camera release ([fork sync](../2026-12-13-fork-video-sharpening-upstream-sync.md)).
- `2026-12-13` Prepare local earlier-dispatch diagnostics, automatic debug-marker delivery and controlled tester instructions ([tester kit](../2026-12-13-video-dispatcher-tester-kit.md)).
