# Built-in process entry points.
# The kernel runs these processes automatically.
# Each process must end with an 'exit' instruction.


bmk "constants"

sbmk "switch"
def SWITCH_HEIGHT   40
def SWITCH_WIDTH    20
def SWITCH_COLOR    255


def SWITCH_Y SCREEN_HEIGHT/2-(SWITCH_HEIGHT/2)

sbmk "cable"
def CABLE_COLOR 7


bmk "help"

# cea vec10_buf, index, 4               # ea = (pa + vec10_buf) + index * 4
# ste f32t, 0, t0                       # schreibt 1 Float an ea
# lde f32t, t0, 0                       # liest 1 Float von ea

#sbmk "vec3 load value"
# Example: Loading a single component directly
#vec3_load_example:
#    cea a0, 0, 1                        # a0 = vector address
#    lde f32t, a0, vector.x              # Load x into a0
#    ret

#sbmk "vec3 store value"
# Example: Storing a single component directly
#vec3_write_example:
#    cea a0, 0, 1                        # a0 = vector address
#    ste f32t, vector.x, a5              # Store a5 into vector.x
#    ret



data1: res i32t 2
data2: res i32t 2
data3: res i32t 2
data4: res i32t 2
data5: res i32t 2

def DATA_SPEED 1.0


# RETURN
# a0: value
data_height:
    frnd t0,0.1,0.9
    fmul t1,t0,SWITCH_HEIGHT+0.0
    fadd t2,t1,SWITCH_Y+0.0
    fcti a0,t2
    ret


# RETURN
# a0: value
width_rand:
    frnd a0,0.1,0.9
    fmul a0,a0,SCREEN_WIDTH+0.0
    fcti a0,a0
    ret


bmk "start"
_start: # Runs once when the VM starts.
    # Initialize your game state here.

    # load
    cea data1,0,1                       # adresse
    cal data_height
    ste i32t, 0, a0                     # y (offset 0)
    cal width_rand
    ste i32t, 4, a0                     # x (offset 4 Bytes bei i32t)

    cea data2,0,1                       # adresse
    cal data_height
    ste i32t, 0, a0
    cal width_rand
    ste i32t, 4, a0

    cea data3,0,1                       # adresse
    cal data_height
    ste i32t, 0, a0
    cal width_rand
    ste i32t, 4, a0

    cea data4,0,1                       # adresse
    cal data_height
    ste i32t, 0, a0
    cal width_rand
    ste i32t, 4, a0

    cea data5,0,1                       # adresse
    cal data_height
    ste i32t, 0, a0
    cal width_rand
    ste i32t, 4, a0

    exit



bmk "update"
_update: # Runs at 60 Hz.
    # Write your game logic here.
    exit


bmk "draw"
_draw: # Runs at 60 Hz and updates the front buffer.
    # Draw graphics to the screen here.



    # Args: a0:pos_x, a1:pos_y, a2:size_x, a3:size_y, a4:luma



    # --- CABLE ---
    mov a0,0
    mov a1,SWITCH_Y
    mov a2,SCREEN_WIDTH
    mov a3,SWITCH_HEIGHT
    mov a4,CABLE_COLOR
    syscall SYS_DRAW_RECT



    # --- SWITCHES ---
    # - Switch 1
    mov a0,0
    mov a1,SWITCH_Y
    mov a2,SWITCH_WIDTH
    mov a3,SWITCH_HEIGHT
    mov a4,SWITCH_COLOR
    syscall SYS_DRAW_RECT

    # - Switch 2
    mov a0,SCREEN_WIDTH-SWITCH_WIDTH
    mov a1,SWITCH_Y
    mov a2,SWITCH_WIDTH
    mov a3,SWITCH_HEIGHT
    mov a4,SWITCH_COLOR
    syscall SYS_DRAW_RECT

    # data
    # - Switch 2
    mov a0,SCREEN_WIDTH-SWITCH_WIDTH
    mov a1,SWITCH_Y
    mov a2,SWITCH_WIDTH
    mov a3,SWITCH_HEIGHT
    mov a4,SWITCH_COLOR
    syscall SYS_DRAW_RECT

    # -- draw and move data ---
    mov a0,data1
    cal mov_draw_data

    mov a0,data2
    cal mov_draw_data

    mov a0,data3
    cal mov_draw_data

    mov a0,data4
    cal mov_draw_data

    mov a0,data5
    cal mov_draw_data


    exit


sbmk "move draw data"
# PARAM
# a0: data_name (pa-relative)
mov_draw_data:
    # Basisadresse in s0 sichern (überlebt syscalls)
    tpa s0, a0

    # load values (y bei +0, x bei +4)
    mov ea, s0
    lde i32t, t1, 0                     # y
    lde i32t, t0, 4                     # x

    # draw
    mov a0, t0                          # pos_x
    mov a1, t1                          # pos_y
    mov a2, 4                           # x_size
    mov a3, 4                           # y_size
    mov a4, SWITCH_COLOR
    syscall SYS_DRAW_RECT

    # add speed (float-rechnung auf x)
    fctf t0, t0
    fadd t0, t0, DATA_SPEED
    fmod t0, t0, SCREEN_WIDTH+0.0
    fcti t0, t0

    # store updated x
    mov ea, s0
    ste i32t, 4, t0
    ret



_input: # Runs when input state changes.
    # React to player input here.
    exit
