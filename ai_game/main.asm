# ==============================================================================
# VOID BREAKER - Main Entry Points (MISA Assembly v0.1.7)
# ==============================================================================

include "constants.asm"
include "state.asm"
include "storage.asm"
include "input.asm"
include "waves.asm"
include "entities.asm"
include "render.asm"

bmk "Entry Points"

# Runs once when the VM starts.
_start:
    cal load_save_data
    cal init_stars
    cal init_bunkers
    str u8t, game_state, STATE_TITLE
    exit


# Runs at 60 Hz.
_update:
    cal update_input_state
    cal update_gameplay
    exit


# Runs at 60 Hz and updates the front buffer.
_draw:
    cal draw_game
    exit
