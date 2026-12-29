# Built-in process entry points.
# The kernel runs these processes automatically.
# Each process must end with an 'exit' instruction.


bmk "Includes"

include "../vec_lib/main.asm"

vec3_coords: res u8t vector.vector_size
vec3_velocity: res u8t vector.vector_size


_start: # Runs once when the VM starts.
    # Initialize your game state here.

    # coordinate player
    mov a0,20.0
    mov a1,20.0
    mov a2,1.0 # is point
    # v player
    mov a3,-0.5
    mov a4,-0.4
    mov a5,0.0 # is vec
    mov a6,vec3_coords
    mov a7,vec3_velocity
    cal vec3_store_2


    exit


_update: # Runs at 60 Hz.
    # Write your game logic here.

    mov a0, vec3_coords
    mov a1, vec3_velocity
    ## Params:
    # a0    : source vec3 A address
    # a1    : source vec3 B address

    cal vec3_load_2
    ## Output:
    # a0..a2: Vec A (x, y, z)
    # a3..a5: Vec B (x, y, z)

    cmp flt, a0, 0.0
    jtr .inverse_x
    cmp fgt, a0, SCREEN_WIDTH - 0.0
    jtr .inverse_x
    jmp .check_y

.inverse_x:
    fmul a3, a3, -1.0

.check_y:
    # --- Y-Grenzen: (y < 1.0) ODER (y > SCREEN_HEIGHT - 1.0) ---
    cmp flt, a1, 0.0
    jtr .inverse_y
    cmp fgt, a1, SCREEN_HEIGHT - 0.0
    jtr .inverse_y
    jmp .add_

.inverse_y:
    fmul a4, a4, -1.0

    .add_:
    fadd a0,a0,a3
    fadd a1,a1,a4

    mov a6,vec3_coords
    mov a7,vec3_velocity
    cal vec3_store_2



    exit


_draw: # Runs at 60 Hz and updates the front buffer.
    # Draw graphics to the screen here.

#    SYS_DRAW_RECT
# Draws a rectangle to the screen.
# Args: a0:pos_x, a1:pos_y, a2:size_x, a3:size_y, a4:lum

    mov a0,vec3_coords
    cal vec3_load
    fcti a0,a0
    fcti a1,a1
    mov a2,1
    mov a3,1
    mov a4,255

    syscall SYS_DRAW_RECT

    exit


_input: # Runs when input state changes.
    # React to player input here.
    exit
