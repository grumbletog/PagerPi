#!/usr/bin/env bash
cd "$(dirname "$0")" || exit 1

while true; do
    if tmux has-session -t pagerpi 2>/dev/null; then
        tmux -2 attach -d -t pagerpi
        tmux has-session -t pagerpi 2>/dev/null && exit 0
    fi

    clear
    echo "======================================"
    echo "                PAGERPI (SDR)                 "
    echo "======================================"
    echo "  1) 900 MHz Band (929 - 932 MHz)"
    echo "  2) VHF Band     (152 - 159 MHz)"
    echo "  3) UHF Band     (454 - 465 MHz)"
    echo "  4) Direct Mode  (Single terminal, no tmux)"
    echo "  5) View Quick Guide & README"
    echo "  6) Band Sweep"
    echo "  q) Exit to Shell"
    echo "======================================"
    read -rsn 1 -p "Choose [1-6, q] (Enter = 1): " choice
    echo ""

    case "$choice" in
        2) BAND="vhf" ;;
        3) BAND="uhf" ;;
        4) python3 pagerpi "900"; continue ;;
        5) less README.md; continue ;;
        6)
            read -rsn 1 -p "Sweep band [1=900, 2=VHF, 3=UHF] (Enter = 1): " bchoice
            echo ""
            case "$bchoice" in
                2) BAND="vhf" ;;
                3) BAND="uhf" ;;
                *) BAND="900" ;;
            esac
            tmux -2 new -s pagerpi "tmux set-option -t pagerpi mouse on >/dev/null 2>&1; exec python3 -c 'import curses, pagerpi as m; m.BAND_MODE=\"$BAND\"; m.CFG=m.os.path.expanduser(f\"~/.pager_freqs_{{m.BAND_MODE}}.json\"); m.DEFAULT_FREQS=m.BAND_FREQS[m.BAND_MODE]; m.FREQS=m.load_freqs(); m.f_idx=0; curses.wrapper(m.ui)'"
            tmux has-session -t pagerpi 2>/dev/null && exit 0
            continue
            ;;
        q|Q|0) exit 0 ;;
        *) BAND="900" ;;
    esac

    tmux -2 new -s pagerpi "tmux set-option -t pagerpi mouse on >/dev/null 2>&1; exec python3 pagerpi \"$BAND\""
    tmux has-session -t pagerpi 2>/dev/null && exit 0
done
