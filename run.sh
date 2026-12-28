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

# tmux refuses to start or attach a session from inside another tmux session, which
# used to make background mode silently fall back to the menu (or exit). Explain instead.
# Returns 0 (and shows the warning) when inside tmux, 1 otherwise.
inside_tmux_warning() {
    [[ -n "${TMUX:-}" ]] || return 1
    local cur
    cur=$(tmux display-message -p '#S' 2>/dev/null)
    {
        clear_screen
        printf 'You are inside a tmux session (%s).\n\n' "${cur:-unknown}"
        printf 'PagerPi background mode cannot start inside another tmux session.\n'
        if tmux has-session -t pagerpi 2>/dev/null; then
            printf 'PagerPi is already running in the background; it will reconnect\n'
            printf 'when you run ./run.sh from outside tmux.\n'
        fi
        printf '\nTo leave this session: type  exit  (closes it)\n'
        printf '                   or press Ctrl+B then D (keeps it running).\n'
        printf 'Then run ./run.sh again. Direct Mode (4) works from here.\n\n'
        printf 'Press any key to return to the menu...'
    } >/dev/tty
    read_key </dev/tty >/dev/null
    return 0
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
    if [[ -z "${TMUX:-}" ]] && tmux has-session -t pagerpi 2>/dev/null; then
        tmux -2 attach -d -t pagerpi
        tmux has-session -t pagerpi 2>/dev/null && exit 0
    fi

    choice=$(menu_select "PAGERPI (SDR)" "Choose [1-6, q]" 0 "${MAIN_ITEMS[@]}")

    case "$choice" in
        2) BAND="vhf" ;;
        3) BAND="uhf" ;;
        4)
            dchoice=$(menu_select "DIRECT MODE" "Band [1-3, q]" 0 "${SWEEP_ITEMS[@]}")
            dchoice="${dchoice//[[:space:]]/}"
            case "$dchoice" in
                1) DBAND="900" ;;
                2) DBAND="vhf" ;;
                3) DBAND="uhf" ;;
                *) continue ;;
            esac
            clear_screen; python3 pagerpi "$DBAND"; continue ;;
        5) clear_screen; less README.md; continue ;;
        6)
            inside_tmux_warning && continue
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

    inside_tmux_warning && continue
    tmux -2 new -s pagerpi "tmux set-option -t pagerpi mouse on >/dev/null 2>&1; exec python3 pagerpi \"$BAND\""
    tmux has-session -t pagerpi 2>/dev/null && exit 0
done
