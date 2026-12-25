#!/usr/bin/env bash
cd "$(dirname "$0")" || exit 1

clear_screen() {
    printf '\033[H\033[2J'
}

read_key() {
    local k rest
    IFS= read -rsn 1 k || return 1
    if [[ "$k" == $'\x1b' ]]; then
        IFS= read -rsn 2 -t 0.05 rest || true
        case "$rest" in
            '[A') echo "UP"; return 0 ;;
            '[B') echo "DOWN"; return 0 ;;
        esac
        echo "ESC"
        return 0
    fi
    case "$k" in
        '') echo "ENTER" ;;
        [fF]) echo "UP" ;;
        [xX]) echo "DOWN" ;;
        *) printf '%s' "$k" ;;
    esac
}

menu_select() {
    local title="$1"
    local prompt="$2"
    local default_idx="$3"
    shift 3
    local -a labels=("$@")
    local count=${#labels[@]}
    local sel=$default_idx
    local key i

    printf '\033[?1049h\033[?25l' >/dev/tty
    trap 'printf "\033[?25h\033[?1049l" >/dev/tty' RETURN

    while true; do
        {
            clear_screen
            printf '======================================\r\n'
            printf '%30s\r\n' "$title"
            printf '======================================\r\n'
            for i in "${!labels[@]}"; do
                if [[ $i -eq $sel ]]; then
                    printf '\033[7m  %s\033[0m\r\n' "${labels[$i]}"
                else
                    printf '  %s\r\n' "${labels[$i]}"
                fi
            done
            printf '======================================\r\n'
            printf '%s (Arrows/f/x + Enter or hotkey): ' "$prompt"
        } >/dev/tty

        key=$(read_key </dev/tty) || { echo "q"; return 0; }
        case "$key" in
            UP)
                sel=$(( (sel - 1 + count) % count ))
                ;;
            DOWN)
                sel=$(( (sel + 1) % count ))
                ;;
            ENTER)
                local label="${labels[$sel]}"
                if [[ "$label" == *")"* ]]; then
                    echo "${label%%)*}"
                else
                    echo "$((sel + 1))"
                fi
                return 0
                ;;
            1|2|3|4|5|6|q|Q|0)
                echo "$key"
                return 0
                ;;
        esac
    done
}

MAIN_ITEMS=(
    "1) 900 MHz Band (929 - 932 MHz)"
    "2) VHF Band     (152 - 159 MHz)"
    "3) UHF Band     (454 - 465 MHz)"
    "4) Direct Mode  (Single terminal, no tmux)"
    "5) View Quick Guide & README"
    "6) Band Sweep"
    "q) Exit to Shell"
)

SWEEP_ITEMS=(
    "1) 900 MHz Band (929 - 932 MHz)"
    "2) VHF Band     (152 - 159 MHz)"
    "3) UHF Band     (454 - 465 MHz)"
    "q) Back to Main Menu"
)

while true; do
    if tmux has-session -t pagerpi 2>/dev/null; then
        tmux -2 attach -d -t pagerpi
        tmux has-session -t pagerpi 2>/dev/null && exit 0
    fi

    choice=$(menu_select "PAGERPI (SDR)" "Choose [1-6, q]" 0 "${MAIN_ITEMS[@]}")

    case "$choice" in
        2) BAND="vhf" ;;
        3) BAND="uhf" ;;
        4) clear_screen; python3 pagerpi "900"; continue ;;
        5) clear_screen; less README.md; continue ;;
        6)
            bchoice=$(menu_select "BAND SWEEP" "Sweep band [1-3, q]" 0 "${SWEEP_ITEMS[@]}")
            bchoice="${bchoice//[[:space:]]/}"
            case "$bchoice" in
                1) BAND="900" ;;
                2) BAND="vhf" ;;
                3) BAND="uhf" ;;
                *) continue ;;
            esac
            tmux -2 new -s pagerpi "tmux set-option -t pagerpi mouse on >/dev/null 2>&1; exec python3 pagerpi \"$BAND\" --sweep"
            tmux has-session -t pagerpi 2>/dev/null && exit 0
            continue
            ;;
        q|Q|0) exit 0 ;;
        *) BAND="900" ;;
    esac

    tmux -2 new -s pagerpi "tmux set-option -t pagerpi mouse on >/dev/null 2>&1; exec python3 pagerpi \"$BAND\""
    tmux has-session -t pagerpi 2>/dev/null && exit 0
done
