# ==============================================================================
# VOID BREAKER - Persistent Storage (High Score & Best Wave)
# ==============================================================================

bmk "Storage"

# Writes current high_score and max_wave to persistent storage.
write_save_data:
    vpsh s0..s1
    lod u32t, s0, high_score
    lod u32t, s1, max_wave

    str u32t, save_buf_magic, SAVE_MAGIC
    str u32t, save_buf_hiscore, s0
    str u32t, save_buf_maxwave, s1

    mov t0, SAVE_MAGIC
    xor t0, s0
    xor t0, s1
    xor t0, 0xa5a55a5a
    str u32t, save_buf_cksum, t0

    mov a0, 0
    mov a1, save_buf_magic
    mov a2, SAVE_BYTES
    syscall SYS_STORAGE_WRITE

    vpop s0..s1
    ret


# Loads high_score and max_wave from persistent storage.
load_save_data:
    vpsh s0..s2

    mov a0, save_buf_magic
    mov a1, 0
    mov a2, SAVE_BYTES
    syscall SYS_STORAGE_READ

    lod u32t, s0, save_buf_magic
    cmp eq, s0, SAVE_MAGIC
    jfs .uninitialized

    lod u32t, s1, save_buf_hiscore
    lod u32t, s2, save_buf_maxwave

    mov t0, SAVE_MAGIC
    xor t0, s1
    xor t0, s2
    xor t0, 0xa5a55a5a
    lod u32t, t1, save_buf_cksum
    cmp eq, t0, t1
    jfs .uninitialized

    cmp lt, s2, 1
    jfs .wave_ok
    mov s2, 1
.wave_ok:
    str u32t, high_score, s1
    str u32t, max_wave, s2
    jmp .done

.uninitialized:
    str u32t, high_score, 0
    str u32t, max_wave, 1
    cal write_save_data

.done:
    vpop s0..s2
    ret


# Checks if current score or wave_num beat the stored records, and saves if so.
try_commit_records:
    vpsh s0..s2
    mov s2, 0

    lod u32t, s0, score
    lod u32t, s1, high_score
    cmp gt, s0, s1
    jfs .check_wave
    str u32t, high_score, s0
    str u8t, new_record_flag, 1
    mov s2, 1

.check_wave:
    lod u32t, s0, wave_num
    lod u32t, s1, max_wave
    cmp gt, s0, s1
    jfs .maybe_save
    str u32t, max_wave, s0
    mov s2, 1

.maybe_save:
    cmp neq, s2, 0
    jfs .done
    cal write_save_data

.done:
    vpop s0..s2
    ret
