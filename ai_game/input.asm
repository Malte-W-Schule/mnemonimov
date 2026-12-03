# ==============================================================================
# VOID BREAKER - Keyboard & Controller Input Handling
# ==============================================================================

bmk "Input"

# Built-in process: runs whenever keyboard events are buffered.
_keyboard_input:
    syscall SYS_GET_KEYBOARD_INPUT
    cmp eq, a0, 0
    jtr .done

    # Normalize uppercase ASCII 'A'..'Z' to lowercase 'a'..'z'
    cmp gte, a0, 'A'
    jfs .check_key
    cmp lte, a0, 'Z'
    jfs .check_key
    orr a0, 0x20

.check_key:
    mov t0, 0
    cmp eq, a0, 'w'
    jfs .r_next1
    mov t0, KH_W
    jmp .mapped
.r_next1:
    cmp eq, a0, 's'
    jfs .r_next2
    mov t0, KH_S
    jmp .mapped
.r_next2:
    cmp eq, a0, 'a'
    jfs .r_next3
    mov t0, KH_A
    jmp .mapped
.r_next3:
    cmp eq, a0, 'd'
    jfs .r_next4
    mov t0, KH_D
    jmp .mapped
.r_next4:
    cmp eq, a0, ' '
    jfs .r_next5
    mov t0, KH_SPACE
    jmp .mapped
.r_next5:
    cmp eq, a0, 'q'
    jfs .r_next6
    mov t0, KH_Q
    jmp .mapped
.r_next6:
    cmp eq, a0, 'e'
    jfs .r_next7
    mov t0, KH_E
    jmp .mapped
.r_next7:
    cmp eq, a0, 'p'
    jfs .r_next8
    mov t0, KH_P
    jmp .mapped
.r_next8:
    cmp eq, a0, KEY_ENTER
    jfs .r_next9
    mov t0, KH_ENTER
    jmp .mapped
.r_next9:
    cmp eq, a0, KEY_UP
    jfs .r_next10
    mov t0, KH_UP
    jmp .mapped
.r_next10:
    cmp eq, a0, KEY_DOWN
    jfs .r_next11
    mov t0, KH_DOWN
    jmp .mapped
.r_next11:
    cmp eq, a0, KEY_LEFT
    jfs .r_next12
    mov t0, KH_LEFT
    jmp .mapped
.r_next12:
    cmp eq, a0, KEY_RIGHT
    jfs .r_next13
    mov t0, KH_RIGHT
    jmp .mapped
.r_next13:
    cmp eq, a0, 'j'
    jfs .r_next14
    mov t0, KH_J
    jmp .mapped
.r_next14:
    cmp eq, a0, KEY_ESC
    jfs .r_next15
    mov t0, KH_ESC
    jmp .mapped
.r_next15:
    cmp eq, a0, 'r'
    jfs .done
    mov t0, KH_R

.mapped:
    and cr, a1, KBE_PRESSED
    jfs .released

    lod u32t, t1, kb_held_raw
    orr t1, t0
    str u32t, kb_held_raw, t1

    and cr, a1, KBE_REPEAT
    jtr .done
    lod u32t, t1, kb_edge_raw
    orr t1, t0
    str u32t, kb_edge_raw, t1
    jmp .done

.released:
    lod u32t, t1, kb_held_raw
    not t2, t0
    and t1, t2
    str u32t, kb_held_raw, t1

.done:
    exit


# Maps (a0 = raw keyboard mask, a1 = controller BTN_* mask) -> a0 = unified INP_* mask.
map_raw_to_unified:
    mov t0, 0

    mov t1, (KH_W | KH_UP)
    and cr, a0, t1
    jtr .r_up_on
    and cr, a1, BTN_UP
    jfs .r_up_done
.r_up_on:
    orr t0, INP_UP
.r_up_done:

    mov t1, (KH_S | KH_DOWN)
    and cr, a0, t1
    jtr .r_dn_on
    and cr, a1, BTN_DOWN
    jfs .r_dn_done
.r_dn_on:
    orr t0, INP_DOWN
.r_dn_done:

    mov t1, (KH_A | KH_LEFT)
    and cr, a0, t1
    jtr .r_lf_on
    and cr, a1, BTN_LEFT
    jfs .r_lf_done
.r_lf_on:
    orr t0, INP_LEFT
.r_lf_done:

    mov t1, (KH_D | KH_RIGHT)
    and cr, a0, t1
    jtr .r_rt_on
    and cr, a1, BTN_RIGHT
    jfs .r_rt_done
.r_rt_on:
    orr t0, INP_RIGHT
.r_rt_done:

    mov t1, (KH_SPACE | KH_J)
    and cr, a0, t1
    jtr .r_fr_on
    and cr, a1, BTN_A
    jfs .r_fr_done
.r_fr_on:
    orr t0, INP_FIRE
.r_fr_done:

    and cr, a0, KH_Q
    jtr .r_df_on
    and cr, a1, BTN_B
    jfs .r_df_done
.r_df_on:
    orr t0, INP_DEFLECTOR
.r_df_done:

    and cr, a0, KH_E
    jtr .r_rb_on
    and cr, a1, BTN_X
    jfs .r_rb_done
.r_rb_on:
    orr t0, INP_RAILBEAM
.r_rb_done:

    mov t1, (KH_P | KH_ESC)
    and cr, a0, t1
    jtr .r_ps_on
    and cr, a1, BTN_START
    jfs .r_ps_done
.r_ps_on:
    orr t0, INP_PAUSE
.r_ps_done:

    mov t1, (KH_ENTER | KH_SPACE)
    and cr, a0, t1
    jtr .r_cf_on
    mov t1, (BTN_A | BTN_START)
    and cr, a1, t1
    jfs .r_cf_done
.r_cf_on:
    orr t0, INP_CONFIRM
.r_cf_done:

    and cr, a0, KH_R
    jtr .r_rs_on
    and cr, a1, BTN_SELECT
    jfs .r_rs_done
.r_rs_on:
    orr t0, INP_RESTART
.r_rs_done:

    mov a0, t0
    ret


# Called once per _update frame to snapshot held & edge inputs.
update_input_state:
    vpsh s0..s3

    syscall SYS_GET_INPUT
    mov s0, a0
    lod u32t, t0, prev_btn_state
    not t0
    and s1, s0, t0
    str u32t, prev_btn_state, s0

    lod u32t, s2, kb_held_raw
    lod u32t, s3, kb_edge_raw
    str u32t, kb_edge_raw, 0

    mov a0, s2
    mov a1, s0
    cal map_raw_to_unified
    str u32t, inp_held, a0

    mov a0, s3
    mov a1, s1
    cal map_raw_to_unified
    str u32t, inp_edge, a0

    vpop s0..s3
    ret
