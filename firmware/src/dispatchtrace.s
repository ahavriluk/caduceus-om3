/* Diagnostic only: observe the dispatcher before it chooses a parameter route. No processing overrides,
 * file operations or waits. After section 6 is available, retain bounded samples from startup onwards. */
.section .hook_vd,"ax"
 jmp vd_gate
 nop
 nop

.section .ext1,"ax"
vd_gate:
 mov (SEC_READY),d0
 and 32,d0
 beq 1f
 jmp vd_enter
1:
 mov a0,a2
 inc4 a2
 mov (a2),a1
 movbu (16,a1),d0
 jmp vd_back

.section .ext15,"ax"              /* section 6, behind the existing readiness gate */
 .set VD_N, 16
 .set VD_ROW, 40
 .set VD_HEAD, 64
 .set VD_SIZE, VD_HEAD + VD_N * VD_ROW
 .set VD_ALIAS, 0x40000000
vd_enter:
 add -24,sp
 mov d0,(4,sp)
 mov d1,(8,sp)
 mov a0,(12,sp)
 mov a1,(16,sp)
 mov mdr,d0
 mov d0,(20,sp)
 call vd_sample,[d2,d3,a2,a3],20
 mov (20,sp),d0
 mov d0,mdr
 mov (16,sp),a1
 mov (12,sp),a0
 mov (8,sp),d1
 mov (4,sp),d0
 add 24,sp
 mov a0,a2                      /* replay all seven displaced bytes */
 inc4 a2
 mov (a2),a1
 movbu (16,a1),d0
 jmp vd_back

/* a0 = context. A row is count, kind, format, flags, key, Sharpness, setting, incoming O+8, decoded route.
 * The route is decoded from the unchanged native switch inputs, not evidence of an encoded recording frame. */
vd_sample:
 add -40,sp
 mov a0,a2
 mov (4,a2),a3
 movbu (16,a3),d0
 mov d0,(4,sp)
 mov -1,d1
 cmp 0,d0
 beq 11f
 cmp 15,d0
 beq 11f
 cmp 3,d0
 bne 12f
11:
 movhu (36,a3),d1
12:
 mov d1,(8,sp)
 movhu (14,a3),d0
 mov d0,(12,sp)
 mov (48,a2),d0
 mov d0,(16,sp)
 mov -128,d0
 mov (4,sp),d1
 cmp 0,d1
 beq 1f
 cmp 15,d1
 bne 2f
1:
 movbu (1724,a3),d0
 extb d0
2:
 mov d0,(20,sp)
 call vs_value,[d2,d3,a2,a3],64
 mov d0,(24,sp)
 mov -1,d0
 mov (4,sp),d1
 cmp 0,d1
 beq 13f
 cmp 15,d1
 beq 13f
 cmp 3,d1
 beq 13f
 cmp 4,d1
 beq 13f
 cmp 10,d1
 bne 3f
13:
 mov (12,a2),a0
 cmp 0,a0
 beq 3f
 mov (8,a0),d0
3:
 mov d0,(28,sp)
 mov (4,sp),d0
 mov (8,sp),d1
 call vd_route,[],0
 mov d0,(32,sp)
 mov vd_state + VD_ALIAS,a3
 mov 1,d0
 bset d0,(a3)
 bne 9f                         /* another CPU samples: never spin */
 mov (4,a3),d0
 inc d0
 mov d0,(4,a3)
 mov (16,a3),d0
 cmp 0,d0
 bne 4f
 mov (8,a3),d0
 inc d0
 mov d0,(8,a3)
4:
 mov a3,a0
 add 24,a0
 mov sp,a1
 add 4,a1
 mov 32,d1
 call ub_cpy,[],0
 mov a3,a2
 add VD_HEAD,a2
 mov VD_N,d3
5:
 mov (a2),d0
 cmp 0,d0
 beq 7f
 mov (4,a2),d0
 mov (4,sp),d1
 cmp d1,d0
 bne 6f
 mov (8,a2),d0
 mov (8,sp),d1
 cmp d1,d0
 bne 6f
 mov (12,a2),d0
 mov (12,sp),d1
 cmp d1,d0
 bne 6f
 mov (16,a2),d0
 mov (16,sp),d1
 cmp d1,d0
 bne 6f
 mov (24,a2),d0
 mov (24,sp),d1
 cmp d1,d0
 beq 8f
6:
 add VD_ROW,a2
 add -1,d3
 bne 5b
 mov (12,a3),d0
 inc d0
 mov d0,(12,a3)
 bra 10f
7:
 mov (20,a3),d0
 inc d0
 mov d0,(20,a3)
8:
 mov (a2),d0
 inc d0
 mov d0,(a2)
 mov a2,a0
 add 4,a0
 mov sp,a1
 add 4,a1
 mov 32,d1
 call ub_cpy,[],0
10:
 mov 1,d0
 bclr d0,(a3)
9:
 add 40,sp
 ret [d2,d3,a2,a3],20

/* d0 kind, d1 format -> unchanged stock switch's destination, or zero (native no-work return). */
vd_route:
 cmp 0,d0
 beq 1f
 cmp 15,d0
 beq 1f
 cmp 4,d0
 beq 4f
 cmp 3,d0
 beq 3f
 cmp 10,d0
 beq 5f
0:
 clr d0
 ret [],0
1:
 lsr 10,d1
 cmp 1,d1
 beq 2f
 cmp 2,d1
 bne 0b
 mov 0x60519e63,d0
 ret [],0
2:
 mov 0x60519e3c,d0
 ret [],0
3:
 mov d1,d0
 lsr 10,d0
 cmp 4,d0
 beq 6f
 cmp 3,d0
 bne 0b
 cmp 0x0c04,d1
 beq 7f
 mov 0x60519e87,d0
 ret [],0
4:
 mov 0x60519f17,d0
 ret [],0
5:
 mov 0x60519f6b,d0
 ret [],0
6:
 mov 0x60519ef9,d0
 ret [],0
7:
 mov 0x60519ea5,d0
 ret [],0

/* The existing debug-report builder calls this. Snapshot under the non-waiting lock, format after releasing it. */
vd_text:
 add -(VD_SIZE + 4),sp
 mov vd_state + VD_ALIAS,a2
 mov 1,d0
 bset d0,(a2)
 bne 8f
 mov sp,a3
 add 4,a3
 mov a3,a0
 mov a2,a1
 mov VD_SIZE,d1
 call ub_cpy,[],0
 mov (16,a2),d0
 inc d0
 mov d0,(16,a2)
 mov (4,a3),d0
 mov d0,(60,a2)
 mov 1,d0
 bclr d0,(a2)
 LGS vd_t0
 mov (4,a3),d0
 LGD
 LGS vd_t1
 mov (8,a3),d0
 LGD
 LGS vd_t2
 mov (12,a3),d0
 LGD
 LGS vd_t3
 mov (16,a3),d0
 LGD
 LGS vd_prev_txt
 mov (60,a3),d0
 LGD
 LGS vd_last_txt
 mov a3,a2
 add 20,a2                     /* last fields at +24 have the same layout as row+4 */
 call vd_fields,[d2,d3,a2,a3],20
 mov (20,a3),d3
 mov a3,a2
 add VD_HEAD,a2
 cmp 0,d3
 beq 7f
6:
 LGS vd_row_txt
 mov (a2),d0
 LGD
 call vd_fields,[d2,d3,a2,a3],20
 add VD_ROW,a2
 add -1,d3
 bne 6b
7:
 LGS vd_end_txt
 bra 9f
8:
 LGS vd_busy_txt
9:
 add VD_SIZE + 4,sp
 ret [d2,d3,a2,a3],24

vd_fields:
 LGS vd_kind_txt
 mov (4,a2),d0
 LGD
 LGS vd_form_txt
 mov (8,a2),d0
 call lg_h,[],0
 LGS vd_flags_txt
 mov (12,a2),d0
 call lg_h,[],0
 LGS vd_key_txt
 mov (16,a2),d0
 call lg_h,[],0
 LGS vd_sharp_txt
 mov (20,a2),d0
 LGD
 LGS vd_setting_txt
 mov (24,a2),d0
 LGD
 LGS vd_input_txt
 mov (28,a2),d0
 call lg_h,[],0
 LGS vd_route_txt
 mov (32,a2),d0
 call lg_h,[],0
 ret [d2,d3,a2,a3],20

 .balign 64
vd_state:
 .space VD_SIZE
 .balign 64
vd_t0: .asciz "\r\nVIDEO DISPATCH (s3): samples "
vd_t1: .asciz "; before first report "
vd_t2: .asciz "; table overflow "
vd_t3: .asciz "; earlier reports "
vd_prev_txt: .asciz "; prior report samples "
vd_last_txt: .asciz "\r\nVD last:"
vd_row_txt: .asciz "\r\nVD row n="
vd_kind_txt: .asciz " kind "
vd_form_txt: .asciz "; format "
vd_flags_txt: .asciz "; flags "
vd_key_txt: .asciz "; key "
vd_sharp_txt: .asciz "; sharp "
vd_setting_txt: .asciz "; setting "
vd_input_txt: .asciz "; incoming O8 "
vd_route_txt: .asciz "; route "
vd_end_txt: .asciz "\r\nVD route decoded from native inputs; O8 is BEFORE dispatch, not final gain. Busy samples skipped.\r\n"
vd_busy_txt: .asciz "\r\nVIDEO DISPATCH (s3): snapshot busy; retry a shutter release.\r\n"
