# Video dispatcher trace alpha.4

**Unofficial diagnostic prerelease for the OM SYSTEM OM-3 on firmware 1.1. Not a confirmed sharpening fix.**
Read [TESTING.txt](TESTING.txt) before considering installation.

This is the fork's sharpening and logging build on upstream `main` at
[`76af19cc28a4f9da68d0d1502386e38f3d2155c6`](https://github.com/androidfanman/caduceus-om3/commit/76af19cc28a4f9da68d0d1502386e38f3d2155c6).
It includes upstream's Picture Mode changes, black-and-white Channel Swap options, even Hue steps, photo XMP, Level
Gauge choice, and viewfinder dial fixes. It is not upstream's packaged `v0.42-beta`. The fork's menu label uses a
separate string ID so it does not replace the Channel Swap R-G label.

The diagnostic code and menu tables moved within the already-loaded section-six reserve to fit the merged code.
The early readiness gates, native resume addresses and loader limits are unchanged.

The checkbox and gain gate still behave as in alpha.3. `VIDEO DISPATCH (s3)` observes before routing; `VIDEO SHARPENING
(s2)` samples the narrower gain hook. Neither identifies encoded frames. The dispatcher includes live-view calls, and
its incoming O+8 is not the final ISP gain. On an earlier camera test, Natural/+2 recordings looked unchanged.
Alpha.4 aims to collect matched clips and logs from that case, not to broaden the override.

The kit is **flashed only**. Generate the update locally from the verified official input. The supplied `CODE.BIN` is
for this build; no film or settings file is supplied by the diagnostic patch. The generated `DEBUG.TXT` is the input
switch; `CADLOG.TXT` is the output. The camera version is `0.42-s4`.

The download includes the exact validation results and checksums. No real camera was used in release verification;
image quality, recording coverage and camera safety remain unverified. Installing an experimental update can disable
the camera. A normal rollback is not guaranteed brick recovery.
