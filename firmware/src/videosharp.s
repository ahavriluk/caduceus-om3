/* Global Video Sharpening Off: the tick on Information 1 applies to eligible live-processing requests.
 * SI's CRC-protected spare word holds bit 0; no per-film values or native Sharpness settings are changed.
 * The final YC helper store runs after every coefficient-table choice. Saved still development and unknown
 * request classes remain stock. Eligibility is class 0x30/0x40 with no development high nibble.
 * This is emulator-tested configuration behavior, not camera-verified video output. */
.section .hook_vs,"ax"
 jmp vs_gate
 .byte 0xcb

.section .ext1,"ax"
vs_gate:
 mov d0,(4,sp)                   /* this local is dead at the helper's return; keep its output register */
 mov (SEC_READY),d0
 and 32,d0
 beq 1f
 jmp vs_gain
1:
 mov (4,sp),d0
 movhu d1,(4,a0)
 ret [d2,d3,a2,a3],88

.section .ext11,"ax"              /* section 6: upstream now fills .ext15; use its checked .ext11 free space */
vs_gain:
 mov (4,sp),d0
 add -40,sp
 mov d0,(4,sp)
 mov d1,(8,sp)
 mov a0,(12,sp)
 mov a1,(16,sp)
 mov mdr,d0
 mov d0,(20,sp)
 mov (8,sp),d0
 mov d0,(36,sp)                  /* native gain before the override */
 clr d0
 mov d0,(28,sp)                  /* eligible */
 mov -2,d0
 mov d0,(32,sp)                  /* setting not read on a rejected request */
 mov (76,sp),a0                  /* stock helper's request pointer at original sp +36 */
 movhu (14,a0),d0
 mov d0,(24,sp)
 btst 0xf000,d0
 bne 9f
 and 0xf0,d0
 cmp 0x30,d0
 beq 1f
 cmp 0x40,d0
 bne 9f
1:
 mov 1,d0
 mov d0,(28,sp)
 call vs_value,[d2,d3,a2,a3],64
 mov d0,(32,sp)
 cmp 1,d0
 bne 9f
 clr d0
 mov d0,(8,sp)
9:
 mov sp,a0
 mov (76,sp),a1
 call vs_sample,[d2,d3,a2,a3],20
 mov (20,sp),d0
 mov d0,mdr
 mov (16,sp),a1
 mov (12,sp),a0
 mov (8,sp),d1
 mov (4,sp),d0
 add 40,sp
 movhu d1,(4,a0)
 ret [d2,d3,a2,a3],88

/* The menu's si_ram is CPU-local cached state. Read a CRC-checked snapshot of the published uncached record,
 * including after the menu changes it; no per-CPU once-only latch can keep an earlier Stock choice. */
vs_value:
 mov sp,a3
 add 4,a3
 mov a3,a0
 mov SI_U,a1
 mov SI_LEN,d1
 call ub_cpy,[],0
 mov (a3),d0
 cmp SI_MAGIC,d0
 bne 8f
 movhu (4,a3),d0
 cmp SI_VER,d0
 bne 8f
 movhu (6,a3),d0
 cmp SI_LEN,d0
 bne 8f
 mov -1,d0
 mov a3,a0
 add 12,a0
 mov SI_LEN - 12,d1
 call sd_crc,[d2,d3],12
 not d0
 mov (8,a3),d1
 cmp d1,d0
 bne 8f
 mov (36,a3),d0
 and 1,d0
 ret [d2,d3,a2,a3],64
8:
 mov -1,d0                      /* invalid snapshot, not a valid Stock choice */
 ret [d2,d3,a2,a3],64

/* Enabled by the first DEBUG.TXT report only. No waits or file writes in the image worker.
 * Uncached, isolated storage and the existing atomic bset pattern avoid cross-CPU lost updates;
 * a busy capture is skipped rather than delaying image processing. */
 .set VD_BYTES, 128
 .set VD_UNC, 0x40000000
vs_sample:
 mov a0,a2
 mov a1,a3
 mov vs_diag + VD_UNC,a0
 mov (4,a0),d0
 cmp 1,d0
 bne 9f
 mov 1,d0
 bset d0,(a0)
 bne 9f
 mov (8,a0),d0
 inc d0
 mov d0,(8,a0)
 mov (24,a2),d0
 mov d0,(32,a0)
 movbu (1724,a3),d1
 extb d1
 mov d1,(36,a0)
 mov (36,a2),d1
 exthu d1
 mov d1,(40,a0)
 mov (8,a2),d1
 exthu d1
 mov d1,(44,a0)
 mov (32,a2),d1
 mov d1,(48,a0)
 mov (28,a2),d1
 mov d1,(52,a0)
 cmp 1,d1
 bne 2f
 mov (12,a0),d1
 inc d1
 mov d1,(12,a0)
 mov (32,a0),d1
 mov d1,(92,a0)
 mov (36,a0),d1
 mov d1,(96,a0)
 mov (40,a0),d1
 mov d1,(100,a0)
 mov (44,a0),d1
 mov d1,(104,a0)
 mov (48,a0),d1
 mov d1,(108,a0)
 mov 28,d2                      /* valid Stock */
 cmp 0,d1
 beq 3f
 mov 16,d2                      /* Off, gain forced to zero */
 cmp 1,d1
 beq 3f
 mov 24,d2                      /* invalid settings snapshot */
 bra 3f
2:
 mov 20,d2                      /* rejected request */
3:
 mov a0,a1
 add d2,a1
 mov (a1),d1
 inc d1
 mov d1,(a1)
 mov (32,a0),d0
 mov 84,d2
 btst 0xf000,d0
 bne 5f
 and 0xf0,d0
 cmp 0x40,d0
 bhi 5f
 lsr 2,d0
 add 64,d0
 mov d0,d2
5:
 mov a0,a1
 add d2,a1
 mov (a1),d1
 inc d1
 mov d1,(a1)
 mov 1,d0
 bclr d0,(a0)
9:
 ret [d2,d3,a2,a3],20

/* Snapshot and format in the existing report builder, never while holding the capture lock. */
vs_text:
 mov vs_diag + VD_UNC,a2
 mov 1,d0
 mov d0,(4,a2)
 bset d0,(a2)
 bne 8f
 mov sp,a3
 add 4,a3
 mov a3,a0
 mov a2,a1
 mov VD_BYTES,d1
 call ub_cpy,[],0
 mov 1,d0
 bclr d0,(a2)
 LGS vs_t0
 call vs_value,[d2,d3,a2,a3],64
 LGD
 LGS vs_t1
 mov (SEC_READY),d0
 call lg_h,[],0
 LGS vs_t2
 mov (8,a3),d0
 LGD
 LGS vs_t3
 mov (12,a3),d0
 LGD
 LGS vs_t4
 mov (16,a3),d0
 LGD
 LGS vs_t5
 mov (20,a3),d0
 LGD
 LGS vs_t6
 mov (24,a3),d0
 LGD
 LGS vs_t7
 mov (28,a3),d0
 LGD
 LGS vs_prev_txt
 mov vs_prev,a2
 mov (a2),d0
 LGD
 LGS vs_t3
 mov (4,a2),d0
 LGD
 LGS vs_t4
 mov (8,a2),d0
 LGD
 mov (8,a3),d0
 mov d0,(a2)
 mov (12,a3),d0
 mov d0,(4,a2)
 mov (16,a3),d0
 mov d0,(8,a2)
 LGS vs_t8
 mov 64,d2
1:
 mov a3,a0
 add d2,a0
 mov (a0),d0
 LGD
 add 4,d2
 cmp 88,d2
 beq 2f
 LGS vs_sep
 bra 1b
2:
 LGS vs_t9
 mov (32,a3),d0
 call lg_h,[],0
 LGS vs_sh
 mov (36,a3),d0
 LGD
 LGS vs_set
 mov (48,a3),d0
 LGD
 LGS vs_gain_txt
 mov (40,a3),d0
 LGD
 LGS vs_sep
 mov (44,a3),d0
 LGD
 LGS vs_t10
 mov (92,a3),d0
 call lg_h,[],0
 LGS vs_sh
 mov (96,a3),d0
 LGD
 LGS vs_set
 mov (108,a3),d0
 LGD
 LGS vs_gain_txt
 mov (100,a3),d0
 LGD
 LGS vs_sep
 mov (104,a3),d0
 LGD
 LGS vs_t11
 ret [d2,d3,a2,a3],152
8:
 LGS vs_busy_txt
 ret [d2,d3,a2,a3],152

 .balign 64
vs_diag:
 .space VD_BYTES
 .balign 64
vs_prev:                         /* the previous report, written only by the report builder */
 .space 12
vs_t0: .asciz "\r\nVIDEO SHARPENING (s2): menu "
vs_t1: .asciz "; ready "
vs_t2: .asciz "; samples "
vs_t3: .asciz "; eligible "
vs_t4: .asciz "; zeroed "
vs_t5: .asciz "; rejected "
vs_t6: .asciz "; invalid record "
vs_t7: .asciz "; stock "
vs_prev_txt: .asciz "\r\nVS previous report: samples "
vs_t8: .asciz "\r\nVS classes (0/10/20/30/40/other): "
vs_t9: .asciz "\r\nVS last: flags "
vs_t10: .asciz "\r\nVS eligible last: flags "
vs_sh: .asciz "; sharp "
vs_set: .asciz "; setting "
vs_gain_txt: .asciz "; gain in/out "
vs_sep: .asciz "/"
vs_t11: .asciz "\r\nVS samples since first debug report; busy samples skipped; setting -1 invalid, -2 rejected.\r\n"
vs_busy_txt: .asciz "\r\nVIDEO SHARPENING (s2): snapshot busy; retry a shutter release after recording.\r\n"

/* The existing SI tick setter toggles modes 1..3; explicit mode 0 accepts only Stock 0 / Off 1. */
vs_sv:
 cmp 3,d1
 bhi 8f
 cmp 0,d1
 bne 1f
 mov a1,d0
 cmp 2,d0
 bcc 8f
 mov VSB,d0
1:
 jmp si_sv2
8:
 mov -268435434,d0
 rets

 .balign 2
vs_title:
 .short 86,105,100,101,111,32,83,104,97,114,112,101,110,105,110,103,32,79,102,102,0
 .balign 4
