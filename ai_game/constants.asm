# ==============================================================================
# VOID BREAKER - Constants & Configuration (MISA v0.1.7)
# ==============================================================================

# --- Screen & Layout ---
def PLAY_MIN_X          8.0
def PLAY_MAX_X          296.0
def PLAYER_MIN_Y        176.0
def PLAYER_MAX_Y        222.0
def PLAYER_W            16
def PLAYER_H            16
def PLAYER_SPEED        2.4
def PLAYER_START_X      152.0
def PLAYER_START_Y      210.0

# --- Game States ---
def STATE_TITLE         0
def STATE_WAVE_INTRO    1
def STATE_PLAYING       2
def STATE_PAUSED        3
def STATE_GAMEOVER      4

# --- Input Bitmasks (Unified Held / Edge) ---
def INP_UP              1
def INP_DOWN            2
def INP_LEFT            4
def INP_RIGHT           8
def INP_FIRE            16
def INP_DEFLECTOR       32
def INP_RAILBEAM        64
def INP_PAUSE           128
def INP_CONFIRM         256
def INP_RESTART         512

# --- Raw Keyboard Held Masks ---
def KH_W                1
def KH_S                2
def KH_A                4
def KH_D                8
def KH_SPACE            16
def KH_Q                32
def KH_E                64
def KH_P                128
def KH_ENTER            256
def KH_UP               512
def KH_DOWN             1024
def KH_LEFT             2048
def KH_RIGHT            4096
def KH_J                8192
def KH_ESC              16384
def KH_R                32768

# --- Player Combat & Abilities ---
def FIRE_COOLDOWN       10
def DEFLECTOR_DURATION  34
def DEFLECTOR_COOLDOWN  120
def RAILBEAM_DURATION   18
def RAILBEAM_HALF_W     7
def INVULN_FRAMES       90
def GRAZE_PAD           10.0
def MAX_ENERGY          100
def START_ENERGY        50

# --- Enemies ---
def MAX_ENEMIES         36
def ENEMY_ACTIVE        0
def ENEMY_KIND          1
def ENEMY_HP            2
def ENEMY_MAX_HP        3
def ENEMY_MODE          4
def ENEMY_FLASH         5
def ENEMY_FIRE_CD       6
def ENEMY_X             8
def ENEMY_Y             12
def ENEMY_HOME_X        16
def ENEMY_HOME_Y        20
def ENEMY_VX            24
def ENEMY_VY            28
def ENEMY_SIZE          32

def KIND_DRONE          0
def KIND_BOMBER         1
def KIND_CRUISER        2
def KIND_DIVER          3
def KIND_SNIPER         4
def KIND_BOSS           5

def EMODE_FORMATION     0
def EMODE_DIVING        1
def EMODE_BOSS          2

# --- Bullets ---
def MAX_BULLETS         48
def BLT_ACTIVE          0
def BLT_KIND            1
def BLT_GRAZED          2
def BLT_X               4
def BLT_Y               8
def BLT_VX              12
def BLT_VY              16
def BLT_SIZE            20

def BTYPE_PLAYER        0
def BTYPE_ENEMY_BOLT    1
def BTYPE_BOMBER        2
def BTYPE_SNIPER        3

# --- Particles & Stars ---
def MAX_PARTICLES       64
def PART_ACTIVE         0
def PART_LIFE           1
def PART_MAX_LIFE       2
def PART_X              4
def PART_Y              8
def PART_VX             12
def PART_VY             16
def PART_SIZE           20

def NUM_STARS           40
def STAR_X              0
def STAR_Y              4
def STAR_SPD            8
def STAR_LUMA           12
def STAR_SIZE           16

# --- Destructible Bunkers ---
def NUM_BUNKERS         3
def BUNKER_W            28
def BUNKER_H            16
def BUNKER_Y            152
def BUNKER_X0           50
def BUNKER_X1           146
def BUNKER_X2           242
def BUNKER_TEX_BYTES    (4 + (BUNKER_W * BUNKER_H))

# --- Storage Magic ---
def SAVE_MAGIC          0x5642524b
def SAVE_BYTES          16
