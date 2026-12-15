# =====================================================
# NIGHT CITY // CYBERPUNK SHELL PROMPT
# =====================================================

CYBER_RED='\[\e[1;38;2;255;0;60m\]'
CYBER_YELLOW='\[\e[1;38;2;252;238;10m\]'
CYBER_WHITE='\[\e[1;38;2;245;245;245m\]'
CYBER_CYAN='\[\e[1;38;2;0;229;255m\]'
CYBER_DIM='\[\e[38;2;120;125;137m\]'
CYBER_RESET='\[\e[0m\]'

# Machine identity + user + hostname + directory + weapon marker
PS1="${CYBER_YELLOW}▣ ${CYBER_RED}\u${CYBER_YELLOW}@${CYBER_WHITE}\h ${CYBER_DIM}// ${CYBER_CYAN}\w ${CYBER_RED}╾━┳═╸${CYBER_RESET} "
