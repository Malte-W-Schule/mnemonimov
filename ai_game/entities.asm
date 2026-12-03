# ==============================================================================
# VOID BREAKER - Gameplay, Combat, Abilities & Physics
# ==============================================================================

bmk "Helper Utilities"

add_score:
    vpsh s0..s2
    lod u16t, t0, combo_count
    div t0, 5
    min t0, 4
    add t0, 1

    mul s0, a0, t0
    lod u32t, s1, score
    add s1, s0
    str u32t, score, s1

    lod u32t, s2, next_extra_life
    cmp gte, s1, s2
    jfs .done
    add s2, 10000
    str u32t, next_extra_life, s2
    lod u8t, t1, player_lives
    cmp lt, t1, 5
    jfs .done
    inc t1
    str u8t, player_lives, t1

.done:
    vpop s0..s2
    ret


add_energy:
    lod u8t, t0, player_energy
    add t0, a0
    clp t0, 0, MAX_ENERGY
    str u8t, player_energy, t0
    ret


trigger_shake:
    lod u8t, t0, shake_timer
    max t0, a0
    str u8t, shake_timer, t0
    ret


spawn_bullet:
    mov t0, 0
.loop:
    cmp lt, t0, MAX_BULLETS
    jfs .done
    cea bullets, t0, BLT_SIZE
    lde u8t, t1, BLT_ACTIVE
    cmp eq, t1, 0
    jtr .found
    inc t0
    jmp .loop

.found:
    ste u8t, BLT_ACTIVE, 1
    ste u8t, BLT_KIND, a0
    ste u8t, BLT_GRAZED, 0
    ste f32t, BLT_X, a1
    ste f32t, BLT_Y, a2
    ste f32t, BLT_VX, a3
    ste f32t, BLT_VY, a4
.done:
    ret


spawn_explosion:
    vpsh s0..s6
    mov s0, a0
    mov s1, a1
    mov s2, a2
    mov s3, a3
    mov s4, 0

.spawn_loop:
    cmp gt, s2, 0
    jfs .done

.find_slot:
    cmp lt, s4, MAX_PARTICLES
    jfs .done
    cea particles, s4, PART_SIZE
    lde u8t, t0, PART_ACTIVE
    cmp eq, t0, 0
    jtr .emit
    inc s4
    jmp .find_slot

.emit:
    frnd s5, 0.0, TAU
    frnd s6, 0.4, s3
    fcos t1, s5
    fmul t1, s6
    fsin t2, s5
    fmul t2, s6
    rnd t3, 14, 30

    cea particles, s4, PART_SIZE
    ste u8t, PART_ACTIVE, 1
    ste u8t, PART_LIFE, t3
    ste u8t, PART_MAX_LIFE, t3
    ste f32t, PART_X, s0
    ste f32t, PART_Y, s1
    ste f32t, PART_VX, t1
    ste f32t, PART_VY, t2

    inc s4
    dec s2
    jmp .spawn_loop

.done:
    vpop s0..s6
    ret


bmk "Stars & Particles"

update_stars:
    psh s0
    mov s0, 0
.loop:
    cmp lt, s0, NUM_STARS
    jfs .done

    cea stars, s0, STAR_SIZE
    lde f32t, t0, STAR_Y
    lde f32t, t1, STAR_SPD
    fadd t0, t1
    cmp flt, t0, 240.0
    jtr .store
    mov t0, 14.0
    rnd t2, 0, SCREEN_WIDTH
    fctf t2
    ste f32t, STAR_X, t2

.store:
    ste f32t, STAR_Y, t0
    inc s0
    jmp .loop
.done:
    pop s0
    ret


update_particles:
    psh s0
    mov s0, 0
.loop:
    cmp lt, s0, MAX_PARTICLES
    jfs .done

    cea particles, s0, PART_SIZE
    lde u8t, t0, PART_ACTIVE
    cmp eq, t0, 0
    jtr .next

    lde u8t, t1, PART_LIFE
    cmp lte, t1, 1
    jfs .step
    ste u8t, PART_ACTIVE, 0
    jmp .next

.step:
    dec t1
    ste u8t, PART_LIFE, t1
    lde f32t, t2, PART_X
    lde f32t, t3, PART_Y
    lde f32t, t4, PART_VX
    lde f32t, t5, PART_VY
    fadd t2, t4
    fadd t3, t5
    fmul t4, 0.95
    fmul t5, 0.95
    ste f32t, PART_X, t2
    ste f32t, PART_Y, t3
    ste f32t, PART_VX, t4
    ste f32t, PART_VY, t5

.next:
    inc s0
    jmp .loop
.done:
    pop s0
    ret


bmk "Damage & Destruction"

damage_player:
    lod u8t, t0, player_invuln
    cmp gt, t0, 0
    jtr .done
    lod u8t, t1, deflector_timer
    cmp gt, t1, 0
    jtr .done

    lod u8t, t2, player_lives
    cmp eq, t2, 0
    jtr .done
    dec t2
    str u8t, player_lives, t2
    str u16t, combo_count, 0
    str u16t, combo_timer, 0
    str u8t, player_invuln, INVULN_FRAMES

    mov a0, 16
    cal trigger_shake

    lod f32t, a0, player_x
    fadd a0, 8.0
    lod f32t, a1, player_y
    fadd a1, 8.0
    mov a2, 22
    mov a3, 2.8
    cal spawn_explosion

    lod u8t, t2, player_lives
    cmp eq, t2, 0
    jfs .done
    str u8t, game_state, STATE_GAMEOVER
    cal try_commit_records

.done:
    ret


damage_enemy:
    vpsh s0..s4
    mov s0, a0
    mov s1, a1

    cea enemies, s0, ENEMY_SIZE
    lde u8t, t0, ENEMY_ACTIVE
    cmp eq, t0, 0
    jtr .done

    lde u8t, s2, ENEMY_HP
    lde u8t, s3, ENEMY_KIND
    sub s2, s1
    cmp gt, s2, 0
    jfs .kill_enemy

    ste u8t, ENEMY_HP, s2
    ste u8t, ENEMY_FLASH, 5
    cmp eq, s3, KIND_BOSS
    jfs .done
    mov a0, 25
    cal add_score
    jmp .done

.kill_enemy:
    lde f32t, s4, ENEMY_X
    lde f32t, a1, ENEMY_Y
    ste u8t, ENEMY_ACTIVE, 0

    lod u16t, t0, alive_enemies
    cmp gt, t0, 0
    jfs .r_cnt_ok
    dec t0
    str u16t, alive_enemies, t0
.r_cnt_ok:

    lod u16t, t1, combo_count
    inc t1
    str u16t, combo_count, t1
    str u16t, combo_timer, 240

    mov a0, 100
    cmp eq, s3, KIND_BOMBER
    jfs .r_k2
    mov a0, 150
    jmp .r_award
.r_k2:
    cmp eq, s3, KIND_DIVER
    jfs .r_k3
    mov a0, 175
    jmp .r_award
.r_k3:
    cmp eq, s3, KIND_SNIPER
    jfs .r_k4
    mov a0, 200
    jmp .r_award
.r_k4:
    cmp eq, s3, KIND_CRUISER
    jfs .r_k5
    mov a0, 250
    jmp .r_award
.r_k5:
    cmp eq, s3, KIND_BOSS
    jfs .r_award
    mov a0, 2000
.r_award:
    psh a1
    cal add_score

    mov a0, 6
    cmp eq, s3, KIND_BOSS
    jfs .r_e_norm
    mov a0, 35
.r_e_norm:
    cal add_energy
    pop a1

    fadd s4, 8.0
    fadd a1, 8.0
    mov a2, 12
    mov a3, 2.2
    cmp eq, s3, KIND_BOSS
    jfs .r_exp_go
    fadd s4, 16.0
    fadd a1, 4.0
    mov a2, 42
    mov a3, 3.6
.r_exp_go:
    mov a0, s4
    cal spawn_explosion

    cmp eq, s3, KIND_BOSS
    jfs .done
    mov a0, 18
    cal trigger_shake

.done:
    vpop s0..s4
    ret


bmk "Player & Abilities"

update_player_movement:
    lod u32t, t0, inp_held
    lod f32t, t1, player_x
    lod f32t, t2, player_y

    and cr, t0, INP_LEFT
    jfs .r_no_l
    fsub t1, PLAYER_SPEED
.r_no_l:
    and cr, t0, INP_RIGHT
    jfs .r_no_r
    fadd t1, PLAYER_SPEED
.r_no_r:
    and cr, t0, INP_UP
    jfs .r_no_u
    fsub t2, PLAYER_SPEED
.r_no_u:
    and cr, t0, INP_DOWN
    jfs .r_no_d
    fadd t2, PLAYER_SPEED
.r_no_d:

    fclp t1, PLAY_MIN_X, PLAY_MAX_X
    fclp t2, PLAYER_MIN_Y, PLAYER_MAX_Y
    str f32t, player_x, t1
    str f32t, player_y, t2
    ret


process_railbeam_hits:
    vpsh s0..s4
    lod f32t, t0, player_x
    fcti s0, t0
    add s0, 8
    str i32t, railbeam_x, s0

    sub s1, s0, RAILBEAM_HALF_W
    add s2, s0, RAILBEAM_HALF_W
    fctf s1
    fctf s2

    mov s3, 0
.b_loop:
    cmp lt, s3, MAX_BULLETS
    jfs .check_enemies
    cea bullets, s3, BLT_SIZE
    lde u8t, t0, BLT_ACTIVE
    cmp eq, t0, 0
    jtr .b_next
    lde u8t, t1, BLT_KIND
    cmp eq, t1, BTYPE_PLAYER
    jtr .b_next
    lde f32t, t2, BLT_X
    cmp flt, t2, s1
    jtr .b_next
    cmp fgt, t2, s2
    jtr .b_next
    ste u8t, BLT_ACTIVE, 0
.b_next:
    inc s3
    jmp .b_loop

.check_enemies:
    lod u8t, t0, railbeam_timer
    rem t0, 3
    cmp eq, t0, 0
    jfs .done

    mov s3, 0
.e_loop:
    cmp lt, s3, MAX_ENEMIES
    jfs .done
    cea enemies, s3, ENEMY_SIZE
    lde u8t, t0, ENEMY_ACTIVE
    cmp eq, t0, 0
    jtr .e_next

    lde u8t, t1, ENEMY_KIND
    lde f32t, t2, ENEMY_X
    mov t3, 16.0
    cmp eq, t1, KIND_BOSS
    jfs .r_w_ok
    mov t3, 48.0
.r_w_ok:
    fadd t3, t2
    cmp flt, t3, s1
    jtr .e_next
    cmp fgt, t2, s2
    jtr .e_next

    mov a0, s3
    mov a1, 1
    cal damage_enemy

.e_next:
    inc s3
    jmp .e_loop

.done:
    vpop s0..s4
    ret


update_player:
    vpsh s0..s3

    lod u8t, t0, player_fire_cd
    cmp gt, t0, 0
    jfs .r_t1
    dec t0
    str u8t, player_fire_cd, t0
.r_t1:
    lod u8t, t0, player_invuln
    cmp gt, t0, 0
    jfs .r_t2
    dec t0
    str u8t, player_invuln, t0
.r_t2:
    lod u8t, t0, deflector_timer
    cmp gt, t0, 0
    jfs .r_t3
    dec t0
    str u8t, deflector_timer, t0
.r_t3:
    lod u8t, t0, deflector_cd
    cmp gt, t0, 0
    jfs .r_t4
    dec t0
    str u8t, deflector_cd, t0
.r_t4:
    lod u8t, t0, deflect_flash
    cmp gt, t0, 0
    jfs .r_t5
    dec t0
    str u8t, deflect_flash, t0
.r_t5:
    lod u16t, t0, combo_timer
    cmp gt, t0, 0
    jfs .r_t6
    dec t0
    str u16t, combo_timer, t0
    cmp eq, t0, 0
    jfs .r_t6
    str u16t, combo_count, 0
.r_t6:

    cal update_player_movement

    lod u32t, s0, inp_held
    lod u32t, s1, inp_edge

    and cr, s1, INP_DEFLECTOR
    jfs .chk_railbeam
    lod u8t, t0, deflector_cd
    cmp eq, t0, 0
    jfs .chk_railbeam
    str u8t, deflector_timer, DEFLECTOR_DURATION
    str u8t, deflector_cd, DEFLECTOR_COOLDOWN

.chk_railbeam:
    and cr, s1, INP_RAILBEAM
    jfs .run_railbeam
    lod u8t, t0, player_energy
    cmp gte, t0, MAX_ENERGY
    jfs .run_railbeam
    lod u8t, t1, railbeam_timer
    cmp eq, t1, 0
    jfs .run_railbeam

    str u8t, player_energy, 0
    str u8t, railbeam_timer, RAILBEAM_DURATION
    lod f32t, t2, player_x
    fcti t2
    add t2, 8
    str i32t, railbeam_x, t2
    mov a0, 12
    cal trigger_shake

.run_railbeam:
    lod u8t, s2, railbeam_timer
    cmp gt, s2, 0
    jfs .chk_fire
    dec s2
    str u8t, railbeam_timer, s2
    cal process_railbeam_hits

.chk_fire:
    and cr, s0, INP_FIRE
    jfs .done
    lod u8t, t0, player_fire_cd
    cmp eq, t0, 0
    jfs .done

    str u8t, player_fire_cd, FIRE_COOLDOWN
    mov a0, BTYPE_PLAYER
    lod f32t, a1, player_x
    fadd a1, 7.0
    lod f32t, a2, player_y
    fsub a2, 4.0
    mov a3, 0.0
    mov a4, -5.8
    cal spawn_bullet

.done:
    vpop s0..s3
    ret


bmk "UFO & Enemies"

update_ufo:
    vpsh s0..s1
    lod u8t, t0, ufo_active
    cmp neq, t0, 0
    jtr .move_ufo

    lod u16t, t1, ufo_timer
    cmp gt, t1, 0
    jfs .spawn_ufo
    dec t1
    str u16t, ufo_timer, t1
    jmp .done

.spawn_ufo:
    str u8t, ufo_active, 1
    rnd t2, 0, 2
    cmp eq, t2, 0
    jfs .from_right
    str f32t, ufo_x, -24.0
    str f32t, ufo_dir, 1.65
    jmp .done
.from_right:
    str f32t, ufo_x, 320.0
    str f32t, ufo_dir, -1.65
    jmp .done

.move_ufo:
    lod f32t, s0, ufo_x
    lod f32t, s1, ufo_dir
    fadd s0, s1
    str f32t, ufo_x, s0
    cmp flt, s0, -28.0
    jtr .despawn
    cmp fgt, s0, 324.0
    jtr .despawn
    jmp .done

.despawn:
    str u8t, ufo_active, 0
    rnd t0, 420, 720
    str u16t, ufo_timer, t0

.done:
    vpop s0..s1
    ret


fire_random_enemy:
    vpsh s0..s3
    lod u16t, s0, alive_enemies
    cmp eq, s0, 0
    jtr .done

    rnd s1, 0, s0
    mov s2, 0
.scan:
    cmp lt, s2, MAX_ENEMIES
    jfs .done
    cea enemies, s2, ENEMY_SIZE
    lde u8t, t0, ENEMY_ACTIVE
    cmp eq, t0, 0
    jtr .next
    cmp eq, s1, 0
    jtr .shoot
    dec s1
.next:
    inc s2
    jmp .scan

.shoot:
    lde u8t, s3, ENEMY_KIND
    lde f32t, a1, ENEMY_X
    fadd a1, 7.0
    lde f32t, a2, ENEMY_Y
    fadd a2, 14.0

    cmp eq, s3, KIND_BOMBER
    jfs .chk_sniper
    mov a0, BTYPE_BOMBER
    mov a3, 0.0
    mov a4, 1.85
    cal spawn_bullet
    jmp .done

.chk_sniper:
    cmp eq, s3, KIND_SNIPER
    jfs .chk_cruiser
    lod f32t, t0, player_x
    fadd t0, 8.0
    fsub t0, a1
    lod f32t, t1, player_y
    fadd t1, 8.0
    fsub t1, a2
    fmul t2, t0, t0
    fmul t3, t1, t1
    fadd t2, t3
    fmax t2, 1.0
    frsqrt t2
    fmul t0, t2
    fmul t1, t2
    fmul a3, t0, 2.85
    fmul a4, t1, 2.85
    mov a0, BTYPE_SNIPER
    cal spawn_bullet
    jmp .done

.chk_cruiser:
    cmp eq, s3, KIND_CRUISER
    jfs .default_bolt
    psh a1
    psh a2
    mov a0, BTYPE_ENEMY_BOLT
    mov a3, -0.45
    mov a4, 2.25
    cal spawn_bullet
    pop a2
    pop a1
    mov a0, BTYPE_ENEMY_BOLT
    mov a3, 0.45
    mov a4, 2.25
    cal spawn_bullet
    jmp .done

.default_bolt:
    mov a0, BTYPE_ENEMY_BOLT
    mov a3, 0.0
    mov a4, 2.25
    cal spawn_bullet

.done:
    vpop s0..s3
    ret


trigger_random_diver:
    mov t0, 0
.loop:
    cmp lt, t0, MAX_ENEMIES
    jfs .done
    cea enemies, t0, ENEMY_SIZE
    lde u8t, t1, ENEMY_ACTIVE
    cmp eq, t1, 0
    jtr .next
    lde u8t, t2, ENEMY_KIND
    cmp eq, t2, KIND_DIVER
    jfs .next
    lde u8t, t3, ENEMY_MODE
    cmp eq, t3, EMODE_FORMATION
    jfs .next

    rnd t4, 0, 3
    cmp eq, t4, 0
    jfs .next
    ste u8t, ENEMY_MODE, EMODE_DIVING
    ste f32t, ENEMY_VX, 0.0
    ste f32t, ENEMY_VY, 1.65
    ste u8t, ENEMY_FIRE_CD, 25
    jmp .done

.next:
    inc t0
    jmp .loop
.done:
    ret


update_boss_ai:
    vpsh s0..s4
    mov s0, a0
    cea enemies, s0, ENEMY_SIZE

    lde u8t, s1, ENEMY_HP
    lde u8t, s2, ENEMY_MAX_HP
    lde f32t, s3, ENEMY_X
    lde f32t, s4, ENEMY_VX

    mov t0, 1.0
    div t1, s2, 2
    cmp lte, s1, t1
    jfs .r_spd_ok
    mov t0, 1.45
.r_spd_ok:
    fmul t2, s4, t0
    fadd s3, t2

    cmp flt, s3, 18.0
    jfs .chk_right
    mov s3, 18.0
    fneg s4
    jmp .save_pos
.chk_right:
    cmp fgt, s3, 254.0
    jfs .save_pos
    mov s3, 254.0
    fneg s4

.save_pos:
    lod u32t, t3, frame_tick
    fctf t3
    fmul t3, 0.05
    fsin t3
    fmul t3, 5.0
    fadd t3, 34.0
    ste f32t, ENEMY_X, s3
    ste f32t, ENEMY_Y, t3
    ste f32t, ENEMY_VX, s4

    lde u8t, t4, ENEMY_FIRE_CD
    cmp gt, t4, 0
    jfs .fire_boss
    dec t4
    ste u8t, ENEMY_FIRE_CD, t4
    jmp .done

.fire_boss:
    mov t5, 42
    div t1, s2, 2
    cmp lte, s1, t1
    jfs .r_cd_set
    mov t5, 28
.r_cd_set:
    ste u8t, ENEMY_FIRE_CD, t5

    fadd s3, 24.0
    fadd t3, 20.0
    mov s4, t3

    mov a0, BTYPE_BOMBER
    mov a1, s3
    mov a2, s4
    mov a3, 0.0
    mov a4, 2.2
    cal spawn_bullet

    mov a0, BTYPE_ENEMY_BOLT
    fsub a1, s3, 14.0
    mov a2, s4
    mov a3, -0.85
    mov a4, 2.35
    cal spawn_bullet

    mov a0, BTYPE_ENEMY_BOLT
    fadd a1, s3, 14.0
    mov a2, s4
    mov a3, 0.85
    mov a4, 2.35
    cal spawn_bullet

    div t1, s2, 2
    cmp lte, s1, t1
    jfs .done
    lod f32t, t0, player_x
    fadd t0, 8.0
    fsub t0, s3
    lod f32t, t1, player_y
    fadd t1, 8.0
    fsub t1, s4
    fmul t2, t0, t0
    fmul t3, t1, t1
    fadd t2, t3
    fmax t2, 1.0
    frsqrt t2
    fmul t0, t2
    fmul t1, t2
    mov a0, BTYPE_SNIPER
    mov a1, s3
    mov a2, s4
    fmul a3, t0, 2.95
    fmul a4, t1, 2.95
    cal spawn_bullet

.done:
    vpop s0..s4
    ret


update_enemies:
    vpsh s0..s6

    lod u8t, t0, wave_is_boss
    cmp eq, t0, 0
    jfs .skip_formation_step

    lod u32t, t0, wave_num
    fctf t0
    fmul t0, 0.02
    fmin t0, 0.16
    fadd t0, 0.30

    lod u16t, t1, alive_enemies
    lod u16t, t2, initial_enemies
    max t2, 1
    fctf t1
    fctf t2
    fdiv t1, t2
    mov t3, 1.0
    fsub t3, t1
    fmul t3, 0.45
    fadd t0, t3

    lod f32t, t4, form_dir
    fmul t0, t4
    lod f32t, s0, form_offset_x
    fadd s0, t0
    str f32t, form_offset_x, s0

    mov s1, 0
    mov s2, 0
.bound_loop:
    cmp lt, s2, MAX_ENEMIES
    jfs .after_bounds
    cea enemies, s2, ENEMY_SIZE
    lde u8t, t0, ENEMY_ACTIVE
    cmp eq, t0, 0
    jtr .b_next
    lde u8t, t1, ENEMY_MODE
    cmp eq, t1, EMODE_FORMATION
    jfs .b_next
    lde f32t, t2, ENEMY_HOME_X
    fadd t2, s0
    cmp fgt, t4, 0.0
    jfs .chk_left_b
    cmp fgt, t2, 294.0
    jfs .b_next
    mov s1, 1
    jmp .after_bounds
.chk_left_b:
    cmp flt, t2, 10.0
    jfs .b_next
    mov s1, 1
    jmp .after_bounds
.b_next:
    inc s2
    jmp .bound_loop

.after_bounds:
    cmp eq, s1, 0
    jtr .skip_formation_step
    fneg t4
    str f32t, form_dir, t4
    lod f32t, t5, form_offset_y
    fadd t5, 5.0
    str f32t, form_offset_y, t5

.skip_formation_step:
    lod f32t, s0, form_offset_x
    lod f32t, s1, form_offset_y
    lod f32t, s2, player_x
    lod f32t, s3, player_y

    mov s4, 0
.enemy_loop:
    cmp lt, s4, MAX_ENEMIES
    jfs .after_enemies

    cea enemies, s4, ENEMY_SIZE
    lde u8t, t0, ENEMY_ACTIVE
    cmp eq, t0, 0
    jtr .e_next

    lde u8t, t1, ENEMY_FLASH
    cmp gt, t1, 0
    jfs .r_fl_ok
    dec t1
    ste u8t, ENEMY_FLASH, t1
.r_fl_ok:

    lde u8t, s5, ENEMY_MODE
    cmp eq, s5, EMODE_FORMATION
    jfs .not_form

    lde f32t, t2, ENEMY_HOME_X
    fadd t2, s0
    lde f32t, t3, ENEMY_HOME_Y
    fadd t3, s1
    ste f32t, ENEMY_X, t2
    ste f32t, ENEMY_Y, t3

    cmp fgt, t3, 200.0
    jfs .chk_player_overlap
    cal damage_player
    fsub s1, 26.0
    str f32t, form_offset_y, s1
    jmp .e_next

.not_form:
    cmp eq, s5, EMODE_DIVING
    jfs .not_diver

    lde f32t, t2, ENEMY_X
    lde f32t, t3, ENEMY_Y
    lde f32t, t4, ENEMY_VX
    lde f32t, t5, ENEMY_VY
    fadd t4, 0.10
    fcos t6, t4
    fmul t6, 1.85
    fadd t2, t6
    fclp t2, 10.0, 294.0
    fadd t3, t5

    cmp fgt, t3, 246.0
    jfs .diver_alive
    ste u8t, ENEMY_MODE, EMODE_FORMATION
    lde f32t, t2, ENEMY_HOME_X
    fadd t2, s0
    lde f32t, t3, ENEMY_HOME_Y
    fadd t3, s1
    ste f32t, ENEMY_X, t2
    ste f32t, ENEMY_Y, t3
    jmp .e_next

.diver_alive:
    ste f32t, ENEMY_X, t2
    ste f32t, ENEMY_Y, t3
    ste f32t, ENEMY_VX, t4

    lde u8t, t6, ENEMY_FIRE_CD
    cmp gt, t6, 0
    jfs .diver_fire
    dec t6
    ste u8t, ENEMY_FIRE_CD, t6
    jmp .chk_player_overlap
.diver_fire:
    ste u8t, ENEMY_FIRE_CD, 48
    cmp flt, t3, 145.0
    jfs .chk_player_overlap
    mov a0, BTYPE_ENEMY_BOLT
    fadd a1, t2, 7.0
    fadd a2, t3, 14.0
    mov a3, 0.0
    mov a4, 2.5
    cal spawn_bullet
    cea enemies, s4, ENEMY_SIZE
    lde f32t, t2, ENEMY_X
    lde f32t, t3, ENEMY_Y
    jmp .chk_player_overlap

.not_diver:
    cmp eq, s5, EMODE_BOSS
    jfs .e_next
    mov a0, s4
    cal update_boss_ai
    jmp .e_next

.chk_player_overlap:
    fsub t4, t2, s2
    fabs t4
    cmp flt, t4, 13.0
    jfs .e_next
    fsub t5, t3, s3
    fabs t5
    cmp flt, t5, 13.0
    jfs .e_next
    cal damage_player

.e_next:
    inc s4
    jmp .enemy_loop

.after_enemies:
    lod u8t, t0, wave_is_boss
    cmp eq, t0, 0
    jfs .done

    lod u16t, t0, form_fire_timer
    cmp gt, t0, 0
    jfs .do_form_fire
    dec t0
    str u16t, form_fire_timer, t0
    jmp .chk_dive_trigger

.do_form_fire:
    lod u32t, t1, wave_num
    mul t2, t1, 3
    sub t3, 50, t2
    max t3, 16
    str u16t, form_fire_timer, t3
    cal fire_random_enemy

.chk_dive_trigger:
    lod u32t, t0, wave_num
    cmp gte, t0, 3
    jfs .done
    lod u16t, t1, dive_timer
    cmp gt, t1, 0
    jfs .launch_diver
    dec t1
    str u16t, dive_timer, t1
    jmp .done

.launch_diver:
    mul t2, t0, 10
    sub t3, 185, t2
    max t3, 75
    str u16t, dive_timer, t3
    cal trigger_random_diver

.done:
    vpop s0..s6
    ret


bmk "Bullets & Bunkers"

erode_bunker:
    vpsh s0..s5
    mov s0, bunker_textures
    mul t0, a0, BUNKER_TEX_BYTES
    add s0, t0

    mov s1, a1
    mov s2, a2
    mov s3, a3
    mul s4, s3, s3

    neg s5, s3
.dy_loop:
    cmp lte, s5, s3
    jfs .done
    add t1, s2, s5
    cmp lt, t1, 0
    jtr .next_dy
    cmp gte, t1, BUNKER_H
    jtr .next_dy

    neg t0, s3
.dx_loop:
    cmp lte, t0, s3
    jfs .next_dy
    add t2, s1, t0
    cmp lt, t2, 0
    jtr .next_dx
    cmp gte, t2, BUNKER_W
    jtr .next_dx

    mul t3, t0, t0
    mul t4, s5, s5
    add t3, t4
    cmp lte, t3, s4
    jfs .next_dx

    stpx s0, t2, t1, 0

.next_dx:
    inc t0
    jmp .dx_loop
.next_dy:
    inc s5
    jmp .dy_loop
.done:
    vpop s0..s5
    ret


update_bullets:
    vpsh s0..s6
    mov s0, 0
.loop:
    cmp lt, s0, MAX_BULLETS
    jfs .done

    cea bullets, s0, BLT_SIZE
    lde u8t, t0, BLT_ACTIVE
    cmp eq, t0, 0
    jtr .next

    lde u8t, s1, BLT_KIND
    lde f32t, s2, BLT_X
    lde f32t, s3, BLT_Y
    lde f32t, t1, BLT_VX
    lde f32t, t2, BLT_VY
    fadd s2, t1
    fadd s3, t2

    cmp flt, s3, 12.0
    jtr .deactivate
    cmp fgt, s3, 240.0
    jtr .deactivate
    cmp flt, s2, -4.0
    jtr .deactivate
    cmp fgt, s2, 322.0
    jtr .deactivate

    ste f32t, BLT_X, s2
    ste f32t, BLT_Y, s3

    fcti s4, s2
    fcti s5, s3
    cmp gte, s5, BUNKER_Y
    jfs .chk_targets
    cmp lt, s5, (BUNKER_Y + BUNKER_H)
    jfs .chk_targets

    mov s6, 0
.bk_loop:
    cmp lt, s6, NUM_BUNKERS
    jfs .chk_targets
    cea bunker_x_table, s6, 4
    lde i32t, t0, 0
    sub t1, s4, t0
    cmp lt, t1, 0
    jtr .bk_next
    cmp gte, t1, BUNKER_W
    jtr .bk_next

    sub t2, s5, BUNKER_Y
    mov t3, bunker_textures
    mul t4, s6, BUNKER_TEX_BYTES
    add t3, t4
    gtpx t5, t3, t1, t2
    cmp gt, t5, 0
    jfs .bk_next

    mov a0, s6
    mov a1, t1
    mov a2, t2
    mov a3, 2
    cmp eq, s1, BTYPE_BOMBER
    jfs .r_rad_ok
    mov a3, 4
.r_rad_ok:
    cal erode_bunker
    mov a0, s2
    mov a1, s3
    mov a2, 5
    mov a3, 1.5
    cal spawn_explosion
    jmp .deactivate

.bk_next:
    inc s6
    jmp .bk_loop

.chk_targets:
    cmp eq, s1, BTYPE_PLAYER
    jfs .enemy_bullet_logic

    lod u8t, t0, ufo_active
    cmp eq, t0, 0
    jtr .vs_enemies
    cmp flt, s3, 30.0
    jfs .vs_enemies
    cmp fgt, s3, 16.0
    jfs .vs_enemies
    lod f32t, t1, ufo_x
    cmp flt, s2, t1
    jtr .vs_enemies
    fadd t1, 24.0
    cmp fgt, s2, t1
    jtr .vs_enemies

    str u8t, ufo_active, 0
    rnd t0, 480, 780
    str u16t, ufo_timer, t0
    mov a0, 300
    cal add_score
    mov a0, 50
    cal add_energy
    mov a0, s2
    mov a1, s3
    mov a2, 20
    mov a3, 2.8
    cal spawn_explosion
    jmp .deactivate

.vs_enemies:
    mov s6, 0
.ve_loop:
    cmp lt, s6, MAX_ENEMIES
    jfs .next
    cea enemies, s6, ENEMY_SIZE
    lde u8t, t0, ENEMY_ACTIVE
    cmp eq, t0, 0
    jtr .ve_next

    lde u8t, t1, ENEMY_KIND
    lde f32t, t2, ENEMY_X
    lde f32t, t3, ENEMY_Y
    mov t4, 15.0
    mov t5, 14.0
    cmp eq, t1, KIND_BOSS
    jfs .r_hb_ok
    mov t4, 46.0
    mov t5, 22.0
.r_hb_ok:
    cmp flt, s2, t2
    jtr .ve_next
    fadd t2, t4
    cmp fgt, s2, t2
    jtr .ve_next
    cmp flt, s3, t3
    jtr .ve_next
    fadd t3, t5
    cmp fgt, s3, t3
    jtr .ve_next

    mov a0, s6
    mov a1, 1
    cal damage_enemy
    jmp .deactivate

.ve_next:
    inc s6
    jmp .ve_loop

.enemy_bullet_logic:
    lod f32t, s4, player_x
    fadd s4, 8.0
    lod f32t, s5, player_y
    fadd s5, 8.0

    fsub t0, s2, s4
    fabs t0
    fsub t1, s3, s5
    fabs t1

    lod u8t, t2, deflector_timer
    cmp gt, t2, 0
    jfs .chk_player_hit
    cmp flt, t0, 14.0
    jfs .chk_player_hit
    cmp flt, t1, 14.0
    jfs .chk_player_hit

    mov a0, 25
    cal add_energy
    mov a0, 50
    cal add_score
    str u8t, deflect_flash, 8
    mov a0, s2
    mov a1, s3
    mov a2, 8
    mov a3, 2.0
    cal spawn_explosion
    jmp .deactivate

.chk_player_hit:
    cmp flt, t0, 6.0
    jfs .chk_graze
    cmp flt, t1, 6.0
    jfs .chk_graze

    cal damage_player
    jmp .deactivate

.chk_graze:
    cea bullets, s0, BLT_SIZE
    lde u8t, t2, BLT_GRAZED
    cmp eq, t2, 0
    jfs .next
    cmp flt, t0, 14.0
    jfs .next
    cmp flt, t1, 14.0
    jfs .next

    ste u8t, BLT_GRAZED, 1
    mov a0, 5
    cal add_energy
    mov a0, 15
    cal add_score
    jmp .next

.deactivate:
    cea bullets, s0, BLT_SIZE
    ste u8t, BLT_ACTIVE, 0

.next:
    inc s0
    jmp .loop
.done:
    vpop s0..s6
    ret


bmk "Gameplay Dispatcher"

update_title_state:
    lod u32t, t0, inp_edge
    and cr, t0, INP_CONFIRM
    jfs .done
    cal start_new_game
.done:
    ret


update_paused_state:
    lod u32t, t0, inp_edge
    and cr, t0, INP_PAUSE
    jfs .chk_restart
    str u8t, game_state, STATE_PLAYING
    ret
.chk_restart:
    and cr, t0, INP_RESTART
    jfs .done
    cal start_new_game
.done:
    ret


update_gameover_state:
    lod u32t, t0, inp_edge
    and cr, t0, INP_CONFIRM
    jfs .done
    cal start_new_game
.done:
    ret


update_wave_intro_state:
    cal update_player_movement

    lod u16t, t0, state_timer
    cmp gt, t0, 0
    jfs .go_play
    dec t0
    str u16t, state_timer, t0
    ret
.go_play:
    str u8t, game_state, STATE_PLAYING
    ret


update_playing_state:
    lod u32t, t0, inp_edge
    and cr, t0, INP_PAUSE
    jfs .run_sim
    str u8t, game_state, STATE_PAUSED
    ret

.run_sim:
    cal update_player
    cal update_ufo
    cal update_enemies
    cal update_bullets

    lod u16t, t0, alive_enemies
    cmp eq, t0, 0
    jfs .done
    lod u32t, t1, wave_num
    inc t1
    str u32t, wave_num, t1
    cal try_commit_records
    cal begin_wave
.done:
    ret


update_gameplay:
    vpsh s0..s1
    lod u32t, s0, frame_tick
    inc s0
    str u32t, frame_tick, s0

    cal update_stars
    cal update_particles

    lod u8t, t0, shake_timer
    cmp gt, t0, 0
    jfs .no_shake
    dec t0
    str u8t, shake_timer, t0
    rnd t1, -3, 4
    rnd t2, -3, 4
    str i8t, shake_x, t1
    str i8t, shake_y, t2
    jmp .state_dispatch
.no_shake:
    str i8t, shake_x, 0
    str i8t, shake_y, 0

.state_dispatch:
    lod u8t, s1, game_state

    cmp eq, s1, STATE_TITLE
    jfs .r_not_title
    cal update_title_state
    jmp .done
.r_not_title:

    cmp eq, s1, STATE_WAVE_INTRO
    jfs .r_not_intro
    cal update_wave_intro_state
    jmp .done
.r_not_intro:

    cmp eq, s1, STATE_PLAYING
    jfs .r_not_playing
    cal update_playing_state
    jmp .done
.r_not_playing:

    cmp eq, s1, STATE_PAUSED
    jfs .r_not_paused
    cal update_paused_state
    jmp .done
.r_not_paused:

    cmp eq, s1, STATE_GAMEOVER
    jfs .done
    cal update_gameover_state

.done:
    vpop s0..s1
    ret
