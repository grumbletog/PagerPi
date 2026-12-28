# PagerPi (`pagerpi`)

A lightweight, terminal-based **POCSAG & FLEX** pager receiver, band scanner, and session logger built in Python (`curses`) for Linux and handheld terminals (such as the M5Stack Cardputer Zero, Raspberry Pi, and desktop terminals).

## Compatibility & Signal Pipeline
* **Supported Hardware:** Any `librtlsdr`-compatible USB dongle (RTL-SDR Blog V3/V4, NooElec NESDR Nano/SMArt, R820T/R820T2/R828D tuners)
* **Demodulator:** `rtl_fm` (`22050 Hz` sample rate, `-l 0` zero squelch)
* **Band Scanner:** `rtl_power` (15-second peak detection across 900 MHz, VHF, and UHF bands)
* **Decoder:** `multimon-ng` (`POCSAG512`, `POCSAG1200`, `POCSAG2400`, `FLEX`)
* **Default Gain:** `25.4 dB` on 900 MHz (prevents strong tower overload) | `33.8 dB` on VHF & UHF

## Default Frequency Presets
* **900 MHz Band (`929–932 MHz`):** Common North American commercial, medical, and nationwide simulcast paging channels (`929.6125M`, `929.6625M`, `929.9375M`, `931.0625M`, `931.2125M`, `931.9375M`)
* **VHF High-Band (`152–159 MHz`):** Regional commercial and on-site facility POCSAG channels (`152.0075M`–`158.7000M`)
* **UHF Band (`454–465 MHz` presets; `454–463 MHz` band sweep):** Commercial Part 22 and campus/hospital on-site paging channels (`454.0250M`–`465.0000M`; `[s]` sweeps `454.0–463.0 MHz`)
* *Custom frequencies can be added or removed directly inside the UI (`[l]`) and are saved per band.*

## Quick Start
1. **Install dependencies:**
   ```bash
   sudo apt-get install -y rtl-sdr multimon-ng python3 tmux
   ```
2. **Launch the decoder:**
   ```bash
   ./run.sh
   ```
   * Select a band (`1`–`3`) for background `tmux` mode, `4` for direct single-terminal mode (pick a band, no `tmux`), `5` for the built-in guide, or `6` for **Band Sweep** (`./run.sh` passes `--sweep` to `pagerpi`).
   * **Detach (keep running in background):** `Ctrl + B`, then `D`
   * **Reattach:** `./run.sh` or `tmux -2 attach -d -t pagerpi`
   * **Already inside tmux?** Background mode can't start inside another `tmux` session; `./run.sh` will say so and tell you how to leave it (Direct Mode still works).

## Keyboard Controls
* `p` — **Start / Pause / Resume** reception (pausing keeps the current session & log open)
* `e` — **End** current session (stops logging so the next `p` starts a fresh session)
* `b` — Switch band live (`900` → `VHF` → `UHF`) without quitting
* `l` — Manage frequency list for the active band (`a` add, `d` delete, `Enter` tune)
* `n` — Tune to the next frequency in the active band
* `a` — Toggle smart auto-scan across saved frequencies (automatically holds on active bursts `|HLD`)
* `s` — Sweep a band (`900 MHz`, `VHF`, `UHF`) to discover active frequencies
* `g` — Cycle RF tuner gain (`19.7`, `25.4`, `29.7`, `33.8` dB)
* `d` — Toggle duplicate & multi-recipient group message collapsing (`DED` / `RAW`)
* `k` — Live keyword or capcode filter with match highlighting (`Left`/`Esc`/`z` to clear)
* `h` — Toggle readable text vs. raw/unparsed frames (`TXT` / `ALL`)
* `v` — Browse and inspect saved session logs (`logs/`)
* `Enter` — Open full-screen view for the selected message (`f`/`x` previous/next message, `w`/`s` or PgUp/PgDn scroll long messages)
* `?` — Open built-in Quick Start Guide & README
* `q` — Quit decoder from any screen and return to the launcher menu (`z`/`Left`/`Esc` goes back one screen; `q` on menu exits to shell)
* **Session Naming:** On launch (or when pressing `p` from `STOPPED`), enter a session name (letters, numbers, spaces, `_`, `-`, or `.`; `Enter` uses the timestamp default, `Esc` cancels) to create `logs/pagers_<name>.log` and `.raw`
* **Frequency List (`[l]`):** `b` switches bands, `g` cycles gain, `a` adds a frequency, `d`/Backspace deletes, `Enter`/`c` tunes
* **Band Sweep (`[s]` or `./run.sh` option `6` / `--sweep`):** Starts directly in sweep mode when launched with `--sweep`; `t` tunes directly to a peak (adding it if missing), `Enter`/`c` toggles add/remove
* **Auto-Scan Timing:** Hops after ~15 seconds without decoded traffic and holds for 10 seconds (`|HLD`) on active bursts

## Features
* **Smart Group Deduplication:** Collapses repeated simulcast broadcasts and multi-recipient group bursts into single `[xN grp]` rows while keeping the longest decoded message.
* **FLEX Header Restoration:** Automatically reconstructs common 2-character clipped FLEX gateway prefixes (`From:`, `Subject:`, `Message:`, `Status:`, etc.) and highlights predicted words in yellow.
* **Live Activity & Smart Scan Hold:** Displays a rolling messages-per-minute counter (`|Xm/m`) in the status bar, hops after ~15 seconds idle during auto-scan, and holds (`|HLD`) for 10 seconds when active traffic arrives.
* **Dual Logging:** Saves clean, timestamped human-readable logs (`.log`) alongside untouched raw decoder streams (`.log.raw`).
* **Status Badges & Recovery:** Header badges report `SDR:OK`, `SDR:BUSY`, `SDR:NO USB`, `PAUSED`, or `STOPPED`, auto-restarting `rtl_fm`/`multimon-ng` when USB is present and surfacing log/reader errors in a modal dialog.

## Acknowledgments
* **Osmocom `rtl-sdr`** (`rtl_fm`, `rtl_power`) for SDR capture and sweep tooling.
* **`multimon-ng`** for POCSAG and FLEX demodulation/decoding.
* **`tmux`** for persistent terminal sessions on handheld and SSH setups.

## License
This project is licensed under the MIT License — see the [LICENSE](LICENSE) file for details.

## Author
* **Crhistian Rivera (K1CRH)**

## Disclaimer
This software is intended for educational, research, and amateur radio monitoring purposes. Always comply with local laws and regulations regarding radio reception and handling of decoded transmissions.
