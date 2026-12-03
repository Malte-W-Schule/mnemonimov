# ==============================================================================
# VOID BREAKER - Shared Memory, Assets & Strings
# ==============================================================================

bmk "Assets"
sprites_tex:        emb file "assets/sprites.png"
font_tex:           emb file "assets/font.png"

bmk "Game State"
game_state:         emb u8t STATE_TITLE
wave_num:           emb u32t 1
wave_is_boss:       emb u8t 0
state_timer:        emb u16t 0
frame_tick:         emb u32t 0
score:              emb u32t 0
high_score:         emb u32t 0
max_wave:           emb u32t 1
next_extra_life:    emb u32t 10000
new_record_flag:    emb u8t 0

combo_count:        emb u16t 0
combo_timer:        emb u16t 0
shake_timer:        emb u8t 0
shake_x:            emb i8t 0
shake_y:            emb i8t 0

bmk "Input State"
kb_held_raw:        emb u32t 0
kb_edge_raw:        emb u32t 0
inp_held:           emb u32t 0
inp_edge:           emb u32t 0
prev_btn_state:     emb u32t 0

bmk "Player State"
player_x:           emb f32t PLAYER_START_X
player_y:           emb f32t PLAYER_START_Y
player_lives:       emb u8t 3
player_fire_cd:     emb u8t 0
player_invuln:      emb u8t 0
player_energy:      emb u8t START_ENERGY
deflector_timer:    emb u8t 0
deflector_cd:       emb u8t 0
railbeam_timer:     emb u8t 0
railbeam_x:         emb i32t 160
deflect_flash:      emb u8t 0

bmk "Formation & UFO State"
form_offset_x:      emb f32t 0.0
form_offset_y:      emb f32t 0.0
form_dir:           emb f32t 1.0
form_fire_timer:    emb u16t 45
dive_timer:         emb u16t 180
alive_enemies:      emb u16t 0
initial_enemies:    emb u16t 0

ufo_active:         emb u8t 0
ufo_x:              emb f32t 0.0
ufo_dir:            emb f32t 1.0
ufo_timer:          emb u16t 480

bmk "Entity Pools"
enemies:            res u8t (MAX_ENEMIES * ENEMY_SIZE), 0
bullets:            res u8t (MAX_BULLETS * BLT_SIZE), 0
particles:          res u8t (MAX_PARTICLES * PART_SIZE), 0
stars:              res u8t (NUM_STARS * STAR_SIZE), 0

bmk "Bunker Textures"
bunker_x_table:     emb i32t BUNKER_X0, BUNKER_X1, BUNKER_X2
bunker_textures:
bunker0_w:          emb u16t BUNKER_W, BUNKER_H
bunker0_px:         res u8t (BUNKER_W * BUNKER_H), 0
bunker1_w:          emb u16t BUNKER_W, BUNKER_H
bunker1_px:         res u8t (BUNKER_W * BUNKER_H), 0
bunker2_w:          emb u16t BUNKER_W, BUNKER_H
bunker2_px:         res u8t (BUNKER_W * BUNKER_H), 0

bmk "Save Buffer"
save_buf_magic:     emb u32t 0
save_buf_hiscore:   emb u32t 0
save_buf_maxwave:   emb u32t 0
save_buf_cksum:     emb u32t 0

bmk "UI Strings"
str_title_1:        emb string "VOID BREAKER"
str_title_sub:      emb string "ORBITAL DEFENSE UNIT"
str_hi_lbl:         emb string "HI:"
str_wave_lbl:       emb string "W:"
str_best_wave:      emb string "BEST WAVE:"
str_ctrl_1:         emb string "WASD : MOVE   SPACE : LASER"
str_ctrl_2:         emb string "Q : DEFLECTOR   E : RAILBEAM"
str_press_start:    emb string "PRESS ENTER OR SPACE"
str_wave_banner:    emb string "WAVE "
str_boss_banner:    emb string "WARNING: SECTOR DREADNOUGHT"
str_paused:         emb string "PAUSED"
str_pause_hint:     emb string "P/ESC: RESUME   R: RESTART"
str_gameover:       emb string "GAME OVER"
str_score_lbl:      emb string "SCORE: "
str_new_record:     emb string "NEW HIGH SCORE!"
str_retry_hint:     emb string "ENTER OR SPACE TO RETRY"
str_combo_x:        emb string "X"
str_q_ready:        emb string "Q"
str_e_ready:        emb string "E"
str_boss_hp:        emb string "DREADNOUGHT"
