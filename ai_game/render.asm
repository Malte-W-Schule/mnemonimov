# ==============================================================================
# VOID BREAKER - Luma Rendering, Bitmap Text, HUD & Overlays
# ==============================================================================

bmk "Bitmap Font & UI Primitives"

draw_char:
    cmp gte, a0, 'a'
    jfs .r_norm_ok
    cmp lte, a0, 'z'
    jfs .r_norm_ok
    sub a0, 32
.r_norm_ok:
    sub t0, a0, 32
    cmp lt, t0, 0
    jtr .ret_early
    cmp gte, t0, 64
    jtr .ret_early

    and t1, t0, 15
    mul a3, t1, 6
    slr t2, t0, 4
    mul a4, t2, 8

    mov a0, font_tex
    mov a5, 6
    mov a6, 8
    mov a7, 0
    syscall SYS_DRAW_TEXTURE_REGION
.ret_early:
    ret


draw_text:
    vpsh s0..s3
    mov s0, a0
    mov s1, a1
    mov s2, a2
    mov s3, 0
.loop:
    cea s0, s3, 1
    lde u8t, t0, 0
    cmp eq, t0, 0
    jtr .done

    mov a0, t0
    mov a1, s1
    mov a2, s2
    cal draw_char

    add s1, 6
    inc s3
    jmp .loop
.done:
    vpop s0..s3
    ret


draw_int:
    vpsh s0..s4
    mov s0, a0
    mov s1, a1
    mov s2, a2
    mov s3, a3

    cmp gt, s3, 0
    jfs .compact

    dec s3
    mul t0, s3, 6
    add s1, t0
    inc s3
.pad_loop:
    cmp gt, s3, 0
    jfs .done
    rem t0, s0, 10
    div s0, 10
    add a0, t0, '0'
    mov a1, s1
    mov a2, s2
    cal draw_char
    sub s1, 6
    dec s3
    jmp .pad_loop

.compact:
    cmp eq, s0, 0
    jfs .push_digits
    mov a0, '0'
    mov a1, s1
    mov a2, s2
    cal draw_char
    jmp .done

.push_digits:
    mov s4, 0
.div_loop:
    cmp gt, s0, 0
    jfs .pop_loop
    rem t0, s0, 10
    div s0, 10
    add t0, '0'
    psh t0
    inc s4
    jmp .div_loop

.pop_loop:
    cmp gt, s4, 0
    jfs .done
    pop a0
    mov a1, s1
    mov a2, s2
    cal draw_char
    add s1, 6
    dec s4
    jmp .pop_loop

.done:
    vpop s0..s4
    ret


draw_panel:
    vpsh s0..s3
    mov s0, a0
    mov s1, a1
    mov s2, a2
    mov s3, a3

    mov a4, 180
    syscall SYS_DRAW_RECT

    add a0, s0, 1
    add a1, s1, 1
    sub a2, s2, 2
    sub a3, s3, 2
    mov a4, 15
    syscall SYS_DRAW_RECT

    vpop s0..s3
    ret


bmk "World Entities"

draw_stars:
    psh s0
    mov s0, 0
.loop:
    cmp lt, s0, NUM_STARS
    jfs .done
    cea stars, s0, STAR_SIZE
    lde f32t, t0, STAR_X
    lde f32t, t1, STAR_Y
    lde u8t, t2, STAR_LUMA
    fcti t0
    fcti t1
    cmp gte, t0, 0
    jfs .next
    cmp lt, t0, SCREEN_WIDTH
    jfs .next
    cmp gte, t1, 14
    jfs .next
    cmp lt, t1, SCREEN_HEIGHT
    jfs .next
    sbpx t0, t1, t2
.next:
    inc s0
    jmp .loop
.done:
    pop s0
    ret


draw_bunkers:
    vpsh s0..s2
    mov s0, a0
    mov s1, a1
    mov s2, 0
.loop:
    cmp lt, s2, NUM_BUNKERS
    jfs .done
    mov a0, bunker_textures
    mul t0, s2, BUNKER_TEX_BYTES
    add a0, t0
    cea bunker_x_table, s2, 4
    lde i32t, a1, 0
    add a1, s0
    mov a2, BUNKER_Y
    add a2, s1
    mov a3, 0
    syscall SYS_DRAW_TEXTURE
    inc s2
    jmp .loop
.done:
    vpop s0..s2
    ret


draw_ufo:
    vpsh s0..s1
    mov s0, a0
    mov s1, a1
    lod u8t, t0, ufo_active
    cmp eq, t0, 0
    jtr .done

    mov a0, sprites_tex
    lod f32t, a1, ufo_x
    fcti a1
    add a1, s0
    mov a2, 18
    add a2, s1
    mov a3, 64
    mov a4, 16
    mov a5, 24
    mov a6, 12
    mov a7, 0
    syscall SYS_DRAW_TEXTURE_REGION
.done:
    vpop s0..s1
    ret


draw_enemies:
    vpsh s0..s6
    mov s0, a0
    mov s1, a1

    lod u32t, t0, frame_tick
    div t0, 20
    and s2, t0, 1

    mov s3, 0
.loop:
    cmp lt, s3, MAX_ENEMIES
    jfs .done
    cea enemies, s3, ENEMY_SIZE
    lde u8t, t0, ENEMY_ACTIVE
    cmp eq, t0, 0
    jtr .next

    lde u8t, s4, ENEMY_KIND
    lde f32t, t1, ENEMY_X
    lde f32t, t2, ENEMY_Y
    fcti s5, t1
    add s5, s0
    fcti s6, t2
    add s6, s1

    cmp eq, s4, KIND_BOSS
    jfs .normal_enemy

    mov a0, sprites_tex
    mov a1, s5
    mov a2, s6
    mov a3, 32
    mov a4, 32
    mov a5, 48
    mov a6, 24
    mov a7, 0
    syscall SYS_DRAW_TEXTURE_REGION

    cea enemies, s3, ENEMY_SIZE
    lde u8t, t0, ENEMY_FLASH
    cmp gt, t0, 0
    jfs .next
    add a0, s5, 16
    add a1, s6, 5
    mov a2, 16
    mov a3, 10
    mov a4, 255
    syscall SYS_DRAW_RECT
    jmp .next

.normal_enemy:
    mov a3, 32
    mov a4, 0
    cmp eq, s4, KIND_BOMBER
    jfs .r_k_cr
    mov a3, 64
    mov a4, 0
    jmp .r_add_anim
.r_k_cr:
    cmp eq, s4, KIND_CRUISER
    jfs .r_k_dv
    mov a3, 96
    mov a4, 0
    jmp .r_add_anim
.r_k_dv:
    cmp eq, s4, KIND_DIVER
    jfs .r_k_sn
    mov a3, 0
    mov a4, 16
    jmp .r_add_anim
.r_k_sn:
    cmp eq, s4, KIND_SNIPER
    jfs .r_add_anim
    mov a3, 32
    mov a4, 16
.r_add_anim:
    mul t0, s2, 16
    add a3, t0

    mov a0, sprites_tex
    mov a1, s5
    mov a2, s6
    mov a5, 16
    mov a6, 16
    mov a7, 0
    syscall SYS_DRAW_TEXTURE_REGION

    cea enemies, s3, ENEMY_SIZE
    lde u8t, t0, ENEMY_FLASH
    cmp gt, t0, 0
    jfs .chk_pips
    add a0, s5, 4
    add a1, s6, 4
    mov a2, 8
    mov a3, 6
    mov a4, 255
    syscall SYS_DRAW_RECT
    jmp .next

.chk_pips:
    cmp eq, s4, KIND_CRUISER
    jfs .next
    lde u8t, t1, ENEMY_HP
    mov a0, s5
    add a0, 4
    mov a1, s6
    add a1, 14
    mul a2, t1, 2
    mov a3, 1
    mov a4, 220
    syscall SYS_DRAW_RECT

.next:
    inc s3
    jmp .loop
.done:
    vpop s0..s6
    ret


draw_railbeam:
    vpsh s0..s3
    mov s0, a0
    mov s1, a1
    lod u8t, s2, railbeam_timer
    cmp eq, s2, 0
    jtr .done

    lod i32t, s3, railbeam_x
    add s3, s0
    lod f32t, t0, player_y
    fcti t0
    add t0, s1
    sub t0, 14
    max t0, 4

    and t1, s2, 2
    mov a4, 110
    cmp eq, t1, 0
    jfs .r_glow_ok
    mov a4, 165
.r_glow_ok:
    sub a0, s3, 7
    mov a1, 14
    mov a2, 14
    mov a3, t0
    syscall SYS_DRAW_RECT

    sub a0, s3, 3
    mov a1, 14
    mov a2, 6
    mov a3, t0
    mov a4, 255
    syscall SYS_DRAW_RECT

.done:
    vpop s0..s3
    ret


draw_player:
    vpsh s0..s3
    mov s0, a0
    mov s1, a1

    lod f32t, t0, player_x
    lod f32t, t1, player_y
    fcti s2, t0
    add s2, s0
    fcti s3, t1
    add s3, s1

    lod u8t, t2, player_invuln
    cmp gt, t2, 0
    jfs .draw_ship
    and cr, t2, 4
    jtr .draw_shield

.draw_ship:
    lod u32t, t3, frame_tick
    and t3, 8
    mov a3, 0
    cmp neq, t3, 0
    jfs .r_thr_ok
    mov a3, 16
.r_thr_ok:
    mov a0, sprites_tex
    mov a1, s2
    mov a2, s3
    mov a4, 0
    mov a5, 16
    mov a6, 16
    mov a7, 0
    syscall SYS_DRAW_TEXTURE_REGION

.draw_shield:
    lod u8t, t0, deflector_timer
    cmp eq, t0, 0
    jtr .done

    mov a0, sprites_tex
    sub a1, s2, 4
    sub a2, s3, 4
    mov a3, 0
    mov a4, 32
    mov a5, 24
    mov a6, 24
    mov a7, 0
    syscall SYS_DRAW_TEXTURE_REGION

.done:
    vpop s0..s3
    ret


draw_bullets:
    vpsh s0..s3
    mov s0, a0
    mov s1, a1
    mov s2, 0
.loop:
    cmp lt, s2, MAX_BULLETS
    jfs .done
    cea bullets, s2, BLT_SIZE
    lde u8t, t0, BLT_ACTIVE
    cmp eq, t0, 0
    jtr .next

    lde u8t, s3, BLT_KIND
    lde f32t, t1, BLT_X
    lde f32t, t2, BLT_Y
    fcti a0, t1
    add a0, s0
    fcti a1, t2
    add a1, s1

    cmp eq, s3, BTYPE_PLAYER
    jfs .not_p
    mov a2, 2
    mov a3, 7
    mov a4, 255
    syscall SYS_DRAW_RECT
    jmp .next

.not_p:
    cmp eq, s3, BTYPE_BOMBER
    jfs .not_b
    sub a0, 2
    sub a1, 2
    mov a2, 5
    mov a3, 5
    mov a4, 175
    syscall SYS_DRAW_RECT
    jmp .next

.not_b:
    cmp eq, s3, BTYPE_SNIPER
    jfs .bolt
    sub a0, 1
    sub a1, 1
    mov a2, 3
    mov a3, 3
    mov a4, 255
    syscall SYS_DRAW_RECT
    jmp .next

.bolt:
    mov a2, 2
    mov a3, 5
    mov a4, 220
    syscall SYS_DRAW_RECT

.next:
    inc s2
    jmp .loop
.done:
    vpop s0..s3
    ret


draw_particles:
    vpsh s0..s2
    mov s0, a0
    mov s1, a1
    mov s2, 0
.loop:
    cmp lt, s2, MAX_PARTICLES
    jfs .done
    cea particles, s2, PART_SIZE
    lde u8t, t0, PART_ACTIVE
    cmp eq, t0, 0
    jtr .next

    lde u8t, t1, PART_LIFE
    lde u8t, t2, PART_MAX_LIFE
    max t2, 1
    lde f32t, t3, PART_X
    lde f32t, t4, PART_Y
    fcti t3
    add t3, s0
    fcti t4
    add t4, s1

    cmp gte, t3, 1
    jfs .next
    cmp lt, t3, (SCREEN_WIDTH - 1)
    jfs .next
    cmp gte, t4, 14
    jfs .next
    cmp lt, t4, (SCREEN_HEIGHT - 1)
    jfs .next

    mul t5, t1, 215
    div t5, t2
    add t5, 40
    clp t5, 40, 255

    div t6, t2, 2
    cmp gt, t1, t6
    jfs .single_px
    mov a0, t3
    mov a1, t4
    mov a2, 2
    mov a3, 2
    mov a4, t5
    syscall SYS_DRAW_RECT
    jmp .next

.single_px:
    sbpx t3, t4, t5

.next:
    inc s2
    jmp .loop
.done:
    vpop s0..s2
    ret


bmk "HUD & Overlays"

draw_hud:
    vpsh s0..s2

    mov a0, 0
    mov a1, 13
    mov a2, SCREEN_WIDTH
    mov a3, 1
    mov a4, 90
    syscall SYS_DRAW_RECT

    lod u32t, a0, score
    mov a1, 4
    mov a2, 3
    mov a3, 6
    cal draw_int

    lod u16t, t0, combo_count
    cmp gte, t0, 5
    jfs .draw_wave_hud
    mov a0, str_combo_x
    mov a1, 46
    mov a2, 3
    cal draw_text
    lod u16t, a0, combo_count
    div a0, 5
    min a0, 4
    add a0, 1
    mov a1, 52
    mov a2, 3
    mov a3, 0
    cal draw_int

.draw_wave_hud:
    mov a0, str_wave_lbl
    mov a1, 108
    mov a2, 3
    cal draw_text
    lod u32t, a0, wave_num
    mov a1, 120
    mov a2, 3
    mov a3, 0
    cal draw_int

    mov a0, str_hi_lbl
    mov a1, 162
    mov a2, 3
    cal draw_text
    lod u32t, a0, high_score
    mov a1, 182
    mov a2, 3
    mov a3, 6
    cal draw_int

    lod u8t, s0, player_lives
    mov s1, 0
.life_loop:
    cmp lt, s1, s0
    jfs .boss_bar
    mov a0, sprites_tex
    mul t0, s1, 10
    sub a1, 308, t0
    mov a2, 3
    mov a3, 96
    mov a4, 16
    mov a5, 8
    mov a6, 8
    mov a7, 0
    syscall SYS_DRAW_TEXTURE_REGION
    inc s1
    jmp .life_loop

.boss_bar:
    lod u8t, t0, wave_is_boss
    cmp eq, t0, 0
    jtr .bottom_bars
    cea enemies, 0, ENEMY_SIZE
    lde u8t, t1, ENEMY_ACTIVE
    cmp eq, t1, 0
    jtr .bottom_bars
    lde u8t, s0, ENEMY_HP
    lde u8t, s1, ENEMY_MAX_HP
    max s1, 1

    mov a0, 99
    mov a1, 16
    mov a2, 122
    mov a3, 6
    mov a4, 90
    syscall SYS_DRAW_RECT
    mov a0, 100
    mov a1, 17
    mov a2, 120
    mov a3, 4
    mov a4, 20
    syscall SYS_DRAW_RECT
    mul a2, s0, 120
    div a2, s1
    mov a0, 100
    mov a1, 17
    mov a3, 4
    mov a4, 240
    syscall SYS_DRAW_RECT

.bottom_bars:
    mov a0, sprites_tex
    mov a1, 4
    mov a2, 230
    mov a3, 104
    mov a4, 16
    mov a5, 8
    mov a6, 8
    mov a7, 0
    syscall SYS_DRAW_TEXTURE_REGION

    mov a0, str_q_ready
    mov a1, 14
    mov a2, 231
    cal draw_text

    mov a0, 22
    mov a1, 232
    mov a2, 42
    mov a3, 5
    mov a4, 80
    syscall SYS_DRAW_RECT

    lod u8t, t0, deflector_cd
    sub t1, DEFLECTOR_COOLDOWN, t0
    mul a2, t1, 40
    div a2, DEFLECTOR_COOLDOWN
    mov a4, 120
    cmp eq, t0, 0
    jfs .r_q_col
    mov a4, 235
.r_q_col:
    mov a0, 23
    mov a1, 233
    mov a3, 3
    syscall SYS_DRAW_RECT

    mov a0, sprites_tex
    mov a1, 214
    mov a2, 230
    mov a3, 112
    mov a4, 16
    mov a5, 8
    mov a6, 8
    mov a7, 0
    syscall SYS_DRAW_TEXTURE_REGION

    mov a0, str_e_ready
    mov a1, 224
    mov a2, 231
    cal draw_text

    mov a0, 232
    mov a1, 232
    mov a2, 82
    mov a3, 5
    mov a4, 80
    syscall SYS_DRAW_RECT

    lod u8t, t0, player_energy
    mul a2, t0, 80
    div a2, MAX_ENERGY
    mov a4, 155
    cmp gte, t0, MAX_ENERGY
    jfs .r_e_col
    lod u32t, t1, frame_tick
    and t1, 8
    mov a4, 255
    cmp eq, t1, 0
    jfs .r_e_col
    mov a4, 185
.r_e_col:
    mov a0, 233
    mov a1, 233
    mov a3, 3
    syscall SYS_DRAW_RECT

    vpop s0..s2
    ret


draw_title_screen:
    psh s0
    lod u32t, t0, frame_tick
    div t0, 20
    and t0, 1
    mul s0, t0, 16

    mov a0, sprites_tex
    mov a1, 92
    mov a2, 34
    add a3, s0, 32
    mov a4, 0
    mov a5, 16
    mov a6, 16
    mov a7, 0
    syscall SYS_DRAW_TEXTURE_REGION

    mov a0, sprites_tex
    mov a1, 152
    mov a2, 34
    add a3, s0, 96
    mov a4, 0
    mov a5, 16
    mov a6, 16
    mov a7, 0
    syscall SYS_DRAW_TEXTURE_REGION

    mov a0, sprites_tex
    mov a1, 212
    mov a2, 34
    add a3, s0, 0
    mov a4, 16
    mov a5, 16
    mov a6, 16
    mov a7, 0
    syscall SYS_DRAW_TEXTURE_REGION

    mov a0, 56
    mov a1, 62
    mov a2, 208
    mov a3, 44
    cal draw_panel

    mov a0, str_title_1
    mov a1, 124
    mov a2, 72
    cal draw_text

    mov a0, str_title_sub
    mov a1, 100
    mov a2, 88
    cal draw_text

    mov a0, str_hi_lbl
    mov a1, 90
    mov a2, 122
    cal draw_text
    lod u32t, a0, high_score
    mov a1, 110
    mov a2, 122
    mov a3, 6
    cal draw_int

    mov a0, str_best_wave
    mov a1, 166
    mov a2, 122
    cal draw_text
    lod u32t, a0, max_wave
    mov a1, 230
    mov a2, 122
    mov a3, 0
    cal draw_int

    mov a0, str_ctrl_1
    mov a1, 79
    mov a2, 152
    cal draw_text

    mov a0, str_ctrl_2
    mov a1, 76
    mov a2, 166
    cal draw_text

    lod u32t, t0, frame_tick
    and cr, t0, 32
    jtr .done
    mov a0, str_press_start
    mov a1, 100
    mov a2, 202
    cal draw_text

.done:
    pop s0
    ret


draw_wave_banner:
    lod u8t, t0, wave_is_boss
    cmp neq, t0, 0
    jtr .boss_msg

    mov a0, 110
    mov a1, 96
    mov a2, 100
    mov a3, 28
    cal draw_panel

    mov a0, str_wave_banner
    mov a1, 136
    mov a2, 106
    cal draw_text
    lod u32t, a0, wave_num
    mov a1, 168
    mov a2, 106
    mov a3, 0
    cal draw_int
    ret

.boss_msg:
    mov a0, 56
    mov a1, 96
    mov a2, 208
    mov a3, 28
    cal draw_panel

    mov a0, str_boss_banner
    mov a1, 79
    mov a2, 106
    cal draw_text
    ret


draw_pause_overlay:
    mov a0, 62
    mov a1, 92
    mov a2, 196
    mov a3, 48
    cal draw_panel

    mov a0, str_paused
    mov a1, 142
    mov a2, 104
    cal draw_text

    mov a0, str_pause_hint
    mov a1, 82
    mov a2, 122
    cal draw_text
    ret


draw_gameover_overlay:
    mov a0, 58
    mov a1, 76
    mov a2, 204
    mov a3, 86
    cal draw_panel

    mov a0, str_gameover
    mov a1, 133
    mov a2, 88
    cal draw_text

    mov a0, str_score_lbl
    mov a1, 110
    mov a2, 108
    cal draw_text
    lod u32t, a0, score
    mov a1, 152
    mov a2, 108
    mov a3, 6
    cal draw_int

    lod u8t, t0, new_record_flag
    cmp eq, t0, 0
    jtr .show_retry
    mov a0, str_new_record
    mov a1, 115
    mov a2, 124
    cal draw_text

.show_retry:
    lod u32t, t0, frame_tick
    and cr, t0, 32
    jtr .done
    mov a0, str_retry_hint
    mov a1, 91
    mov a2, 144
    cal draw_text
.done:
    ret


draw_game:
    vpsh s0..s2
    lod i8t, s0, shake_x
    lod i8t, s1, shake_y

    cal draw_stars

    lod u8t, s2, game_state
    cmp eq, s2, STATE_TITLE
    jfs .draw_world
    cal draw_title_screen
    jmp .done

.draw_world:
    mov a0, s0
    mov a1, s1
    cal draw_bunkers

    mov a0, s0
    mov a1, s1
    cal draw_ufo

    mov a0, s0
    mov a1, s1
    cal draw_enemies

    mov a0, s0
    mov a1, s1
    cal draw_railbeam

    mov a0, s0
    mov a1, s1
    cal draw_player

    mov a0, s0
    mov a1, s1
    cal draw_bullets

    mov a0, s0
    mov a1, s1
    cal draw_particles

    cal draw_hud

    cmp eq, s2, STATE_WAVE_INTRO
    jfs .r_chk_p
    cal draw_wave_banner
    jmp .done
.r_chk_p:
    cmp eq, s2, STATE_PAUSED
    jfs .r_chk_go
    cal draw_pause_overlay
    jmp .done
.r_chk_go:
    cmp eq, s2, STATE_GAMEOVER
    jfs .done
    cal draw_gameover_overlay

.done:
    vpop s0..s2
    ret
