# ==============================================================================
# VOID BREAKER - Starfield, Bunkers, Game Reset & Wave Spawning
# ==============================================================================

bmk "Waves & Setup"

init_stars:
    vpsh s0..s2
    mov s0, 0
.loop:
    cmp lt, s0, NUM_STARS
    jfs .done

    rnd t0, 0, SCREEN_WIDTH
    fctf t0
    rnd t1, 16, SCREEN_HEIGHT
    fctf t1

    and cr, s0, 1
    jtr .bright_star
    mov t2, 0.35
    mov t3, 60
    jmp .store_star
.bright_star:
    mov t2, 0.85
    mov t3, 130

.store_star:
    cea stars, s0, STAR_SIZE
    ste f32t, STAR_X, t0
    ste f32t, STAR_Y, t1
    ste f32t, STAR_SPD, t2
    ste u8t, STAR_LUMA, t3

    inc s0
    jmp .loop
.done:
    vpop s0..s2
    ret


init_bunkers:
    vpsh s0..s4
    mov s0, 0
.bunker_loop:
    cmp lt, s0, NUM_BUNKERS
    jfs .done

    mov s1, bunker_textures
    mul t0, s0, BUNKER_TEX_BYTES
    add s1, t0

    mov s2, 0
.y_loop:
    cmp lt, s2, BUNKER_H
    jfs .next_bunker

    mov s3, 0
.x_loop:
    cmp lt, s3, BUNKER_W
    jfs .next_y

    mov s4, 150

    cmp eq, s2, 0
    jfs .r_c1
    cmp lt, s3, 3
    jtr .clear_px
    cmp gte, s3, (BUNKER_W - 3)
    jtr .clear_px
    mov s4, 230
.r_c1:
    cmp eq, s2, 1
    jfs .r_c2
    cmp lt, s3, 2
    jtr .clear_px
    cmp gte, s3, (BUNKER_W - 2)
    jtr .clear_px
.r_c2:
    cmp eq, s2, 2
    jfs .r_c3
    cmp lt, s3, 1
    jtr .clear_px
    cmp gte, s3, (BUNKER_W - 1)
    jtr .clear_px
.r_c3:

    cmp gte, s2, 11
    jfs .r_arch1
    cmp gte, s3, 9
    jfs .r_arch1
    cmp lte, s3, 18
    jtr .clear_px
.r_arch1:
    cmp eq, s2, 10
    jfs .r_edge_hi
    cmp gte, s3, 11
    jfs .r_edge_hi
    cmp lte, s3, 16
    jtr .clear_px

.r_edge_hi:
    cmp eq, s2, 0
    jtr .rim_px
    cmp eq, s2, (BUNKER_H - 1)
    jtr .rim_px
    cmp eq, s3, 0
    jtr .rim_px
    cmp eq, s3, (BUNKER_W - 1)
    jtr .rim_px
    jmp .write_px

.rim_px:
    mov s4, 225
    jmp .write_px

.clear_px:
    mov s4, 0

.write_px:
    stpx s1, s3, s2, s4
    inc s3
    jmp .x_loop

.next_y:
    inc s2
    jmp .y_loop

.next_bunker:
    inc s0
    jmp .bunker_loop

.done:
    vpop s0..s4
    ret


clear_projectiles_and_fx:
    mov t0, 0
.b_loop:
    cmp lt, t0, MAX_BULLETS
    jfs .p_init
    cea bullets, t0, BLT_SIZE
    ste u8t, BLT_ACTIVE, 0
    inc t0
    jmp .b_loop

.p_init:
    mov t0, 0
.p_loop:
    cmp lt, t0, MAX_PARTICLES
    jfs .done
    cea particles, t0, PART_SIZE
    ste u8t, PART_ACTIVE, 0
    inc t0
    jmp .p_loop

.done:
    ret


pick_row_kind:
    cmp eq, a0, 1
    jfs .w2
    cmp eq, a1, 0
    jfs .r_ret_drone
    mov a0, KIND_BOMBER
    ret
.r_ret_drone:
    mov a0, KIND_DRONE
    ret

.w2:
    cmp eq, a0, 2
    jfs .w3
    cmp eq, a1, 0
    jfs .r_w2r1
    mov a0, KIND_CRUISER
    ret
.r_w2r1:
    cmp eq, a1, 1
    jfs .r_w2d
    mov a0, KIND_BOMBER
    ret
.r_w2d:
    mov a0, KIND_DRONE
    ret

.w3:
    cmp eq, a0, 3
    jfs .w4
    cmp eq, a1, 0
    jfs .r_w3r1
    mov a0, KIND_CRUISER
    ret
.r_w3r1:
    cmp eq, a1, 1
    jfs .r_w3r2
    mov a0, KIND_DIVER
    ret
.r_w3r2:
    cmp eq, a1, 2
    jfs .r_w3d
    mov a0, KIND_BOMBER
    ret
.r_w3d:
    mov a0, KIND_DRONE
    ret

.w4:
    cmp eq, a0, 4
    jfs .w6plus
    cmp eq, a1, 0
    jfs .r_w4r1
    mov a0, KIND_SNIPER
    ret
.r_w4r1:
    cmp eq, a1, 1
    jfs .r_w4r2
    mov a0, KIND_CRUISER
    ret
.r_w4r2:
    cmp eq, a1, 2
    jfs .r_w4r3
    mov a0, KIND_DIVER
    ret
.r_w4r3:
    mov a0, KIND_BOMBER
    ret

.w6plus:
    cmp eq, a1, 0
    jfs .r_w6r1
    mov a0, KIND_SNIPER
    ret
.r_w6r1:
    cmp eq, a1, 1
    jfs .r_w6r2
    mov a0, KIND_CRUISER
    ret
.r_w6r2:
    cmp eq, a1, 2
    jfs .r_w6r3
    mov a0, KIND_DIVER
    ret
.r_w6r3:
    cmp gte, a0, 8
    jfs .r_w6b
    mov a0, KIND_SNIPER
    ret
.r_w6b:
    mov a0, KIND_BOMBER
    ret


get_kind_hp:
    cmp eq, a0, KIND_BOMBER
    jfs .r_chk_cr
    mov a0, 2
    ret
.r_chk_cr:
    cmp eq, a0, KIND_CRUISER
    jfs .r_chk_sn
    mov t0, 3
    cmp gte, a1, 8
    jfs .r_ret_t0
    mov t0, 4
.r_ret_t0:
    mov a0, t0
    ret
.r_chk_sn:
    cmp eq, a0, KIND_SNIPER
    jfs .r_other
    mov t0, 1
    cmp gte, a1, 7
    jfs .r_ret_s0
    mov t0, 2
.r_ret_s0:
    mov a0, t0
    ret
.r_other:
    mov a0, 1
    ret


spawn_boss_wave:
    vpsh s0..s2
    lod u32t, s0, wave_num

    mul s1, s0, 5
    add s1, 25
    clp s1, 30, 240

    cea enemies, 0, ENEMY_SIZE
    ste u8t, ENEMY_ACTIVE, 1
    ste u8t, ENEMY_KIND, KIND_BOSS
    ste u8t, ENEMY_HP, s1
    ste u8t, ENEMY_MAX_HP, s1
    ste u8t, ENEMY_MODE, EMODE_BOSS
    ste u8t, ENEMY_FLASH, 0
    ste u8t, ENEMY_FIRE_CD, 45
    ste f32t, ENEMY_X, 136.0
    ste f32t, ENEMY_Y, 34.0
    ste f32t, ENEMY_HOME_X, 136.0
    ste f32t, ENEMY_HOME_Y, 34.0
    ste f32t, ENEMY_VX, 1.15
    ste f32t, ENEMY_VY, 0.0

    mov s2, 1
    cmp gte, s0, 10
    jfs .set_cnt

    cea enemies, 1, ENEMY_SIZE
    ste u8t, ENEMY_ACTIVE, 1
    ste u8t, ENEMY_KIND, KIND_SNIPER
    ste u8t, ENEMY_HP, 2
    ste u8t, ENEMY_MAX_HP, 2
    ste u8t, ENEMY_MODE, EMODE_FORMATION
    ste u8t, ENEMY_FLASH, 0
    ste u8t, ENEMY_FIRE_CD, 60
    ste f32t, ENEMY_X, 44.0
    ste f32t, ENEMY_Y, 64.0
    ste f32t, ENEMY_HOME_X, 44.0
    ste f32t, ENEMY_HOME_Y, 64.0
    ste f32t, ENEMY_VX, 0.0
    ste f32t, ENEMY_VY, 0.0

    cea enemies, 2, ENEMY_SIZE
    ste u8t, ENEMY_ACTIVE, 1
    ste u8t, ENEMY_KIND, KIND_SNIPER
    ste u8t, ENEMY_HP, 2
    ste u8t, ENEMY_MAX_HP, 2
    ste u8t, ENEMY_MODE, EMODE_FORMATION
    ste u8t, ENEMY_FLASH, 0
    ste u8t, ENEMY_FIRE_CD, 90
    ste f32t, ENEMY_X, 260.0
    ste f32t, ENEMY_Y, 64.0
    ste f32t, ENEMY_HOME_X, 260.0
    ste f32t, ENEMY_HOME_Y, 64.0
    ste f32t, ENEMY_VX, 0.0
    ste f32t, ENEMY_VY, 0.0

    mov s2, 3

.set_cnt:
    str u16t, alive_enemies, s2
    str u16t, initial_enemies, s2
    vpop s0..s2
    ret


begin_wave:
    vpsh s0..s5

    cal clear_projectiles_and_fx
    str u8t, game_state, STATE_WAVE_INTRO
    str u16t, state_timer, 75
    str f32t, form_offset_x, 0.0
    str f32t, form_offset_y, 0.0
    str f32t, form_dir, 1.0
    str u16t, form_fire_timer, 45
    str u16t, dive_timer, 150
    str u8t, railbeam_timer, 0

    mov t0, 0
.clr_e:
    cmp lt, t0, MAX_ENEMIES
    jfs .check_boss
    cea enemies, t0, ENEMY_SIZE
    ste u8t, ENEMY_ACTIVE, 0
    inc t0
    jmp .clr_e

.check_boss:
    lod u32t, s0, wave_num
    rem t0, s0, 5
    cmp eq, t0, 0
    jfs .normal_wave

    str u8t, wave_is_boss, 1
    cal spawn_boss_wave
    jmp .done

.normal_wave:
    str u8t, wave_is_boss, 0

    cmp gt, s0, 1
    jfs .calc_grid
    rem t0, s0, 5
    cmp eq, t0, 1
    jfs .calc_grid
    cal init_bunkers

.calc_grid:
    mov s1, 8
    cmp gte, s0, 3
    jfs .r_cols_ok
    mov s1, 9
.r_cols_ok:
    mov s2, 4
    mov s5, 0

    mul t0, s1, 26
    sub t1, SCREEN_WIDTH, t0
    div t1, 2
    add t1, 5
    fctf t1
    mov s3, t1

    mov s4, 0
.row_loop:
    cmp lt, s4, s2
    jfs .finish_spawn

    mov a0, s0
    mov a1, s4
    cal pick_row_kind
    mov t5, a0

    mov a0, t5
    mov a1, s0
    cal get_kind_hp
    mov t6, a0

    mov t0, 0
.col_loop:
    cmp lt, t0, s1
    jfs .next_row

    fctf t1, t0
    fmul t1, 26.0
    fadd t1, s3

    fctf t2, s4
    fmul t2, 20.0
    fadd t2, 32.0

    cea enemies, s5, ENEMY_SIZE
    ste u8t, ENEMY_ACTIVE, 1
    ste u8t, ENEMY_KIND, t5
    ste u8t, ENEMY_HP, t6
    ste u8t, ENEMY_MAX_HP, t6
    ste u8t, ENEMY_MODE, EMODE_FORMATION
    ste u8t, ENEMY_FLASH, 0
    rnd t3, 30, 120
    ste u8t, ENEMY_FIRE_CD, t3
    ste f32t, ENEMY_X, t1
    ste f32t, ENEMY_Y, t2
    ste f32t, ENEMY_HOME_X, t1
    ste f32t, ENEMY_HOME_Y, t2
    ste f32t, ENEMY_VX, 0.0
    ste f32t, ENEMY_VY, 0.0

    inc s5
    inc t0
    jmp .col_loop

.next_row:
    inc s4
    jmp .row_loop

.finish_spawn:
    str u16t, alive_enemies, s5
    str u16t, initial_enemies, s5

.done:
    vpop s0..s5
    ret


start_new_game:
    str u32t, score, 0
    str u32t, wave_num, 1
    str u32t, next_extra_life, 10000
    str u8t, new_record_flag, 0
    str u16t, combo_count, 0
    str u16t, combo_timer, 0
    str u8t, shake_timer, 0

    str f32t, player_x, PLAYER_START_X
    str f32t, player_y, PLAYER_START_Y
    str u8t, player_lives, 3
    str u8t, player_fire_cd, 0
    str u8t, player_invuln, 60
    str u8t, player_energy, START_ENERGY
    str u8t, deflector_timer, 0
    str u8t, deflector_cd, 0
    str u8t, railbeam_timer, 0
    str u8t, deflect_flash, 0

    str u8t, ufo_active, 0
    str u16t, ufo_timer, 450

    cal init_bunkers
    cal begin_wave
    ret
