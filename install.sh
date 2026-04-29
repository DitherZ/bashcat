#!/usr/bin/env bash

#  /███████   /██████   /██████  /██   /██  /██████   /██████  /████████
# | ██__  ██ /██__  ██ /██__  ██| ██  | ██ /██__  ██ /██__  ██|__  ██__/
# | ██  \ ██| ██  \ ██| ██  \__/| ██  | ██| ██  \__/| ██  \ ██   | ██
# | ███████ | ████████|  ██████ | ████████| ██      | ████████   | ██
# | ██__  ██| ██__  ██ \____  ██| ██__  ██| ██      | ██__  ██   | ██
# | ██  \ ██| ██  | ██ /██  \ ██| ██  | ██| ██    ██| ██  | ██   | ██
# | ███████/| ██  | ██|  ██████/| ██  | ██|  ██████/| ██  | ██   | ██
# |_______/ |__/  |__/ \______/ |__/  |__/ \______/ |__/  |__/   |__/

# ╒═══ INSTALL ══════════════════════════════════════════════════════════════════════════════════════╕
# ├──────────────────────────────────────────────────────────────────────────────────────────────────┤
# │ >> FILEPATH:       install.sh  (run via curl | bash)                                             │
# │ >> AUTHOR:         DitherZ  /  https://github.com/DitherZ                                        │
# │ >> DESCRIPTION:    Installer for bashcat v3.1.0 — clones repo, installs binary, wires .zshrc    │
# │ >> VERSION LOG:    29 April — v1.0.5 | --uninstall flag; clear on start; banner/zshrc fixes │
# │                                                                                                  │
# ╰──────────────────────────────────────────────────────────────────────────────────────────────────╯

# ════ CONFIG ════════════════════════════════════════════════════════════════════════════════════════ #

REPO_URL="https://github.com/DitherZ/bashcat.git"
VERSION="3.1.0"
CLONE_DIR="/tmp/bashcat-${VERSION}"
INSTALL_DIR="${HOME}/.local/bin"
BINARY_NAME="bashcat"
ZSHRC="${HOME}/.zshrc"
ENV_MARKER="# Bashcat Environment Variables"
ENV_LINE='eval "$(bashcat --env)"'

# ════ DRY-RUN FLAG ══════════════════════════════════════════════════════════════════════════════════ #

DRY_RUN=0
UNINSTALL=0
for _arg in "$@"; do
    [[ "$_arg" == "--dry-run" ]]  && DRY_RUN=1
    [[ "$_arg" == "--uninstall" ]] && UNINSTALL=1
done

# _run <description> <cmd> [args...]
# In live mode: executes the command.
# In dry-run mode: prints a dimmed preview line and skips execution.
_run() {
    local _desc="$1"; shift
    if [[ $DRY_RUN -eq 1 ]]; then
        local _F
        _F=$(_bc_rgb_seq 55 fg)
        printf '%b\n' "   ${_F}~${RC} ${DIM}[dry]${RC} ${DIM}${_desc}${RC}   ${ITL}$(printf '%q ' "$@")${RC}"
    else
        "$@"
    fi
}

# _run_shell <description> <shell_string>
# Like _run but for compound shell expressions that can't be passed as args.
_run_shell() {
    local _desc="$1" _expr="$2"
    if [[ $DRY_RUN -eq 1 ]]; then
        local _F
        _F=$(_bc_rgb_seq 55 fg)
        printf '%b\n' "   ${_F}~${RC} ${DIM}[dry]${RC} ${DIM}${_desc}${RC}   ${ITL}${_expr}${RC}"
    else
        eval "$_expr"
    fi
}

# ════ ALREADY-INSTALLED CHECK ═══════════════════════════════════════════════════════════════════════ #

ALREADY_INSTALLED=0

check_existing() {
    local _bin="${INSTALL_DIR}/${BINARY_NAME}"
    if command -v "${BINARY_NAME}" &>/dev/null || [[ -x "${_bin}" ]]; then
        ALREADY_INSTALLED=1
        local _found_path
        _found_path=$(command -v "${BINARY_NAME}" 2>/dev/null || echo "${_bin}")

        _section 30 "ALREADY INSTALLED"
        _done "${BOLD}${BINARY_NAME}${RC} found at $(_bc_rgb_seq 40 fg)${_found_path}${RC}"

        # ── verify binary is executable ──────────────────────────────────────
        _section 50 "VERIFY"
        if [[ -x "${_found_path}" ]]; then
            _done "Binary is executable"
        else
            _warn "Binary exists but is not executable — fixing"
            chmod u+rwx,g+rx,o+rx "${_found_path}"
            _done "Permissions corrected $(_bc_rgb_seq 40 fg)$(stat -c '%A' "${_found_path}")${RC}"
        fi

        # ── verify $PATH ──────────────────────────────────────────────────────
        if echo "$PATH" | tr ':' '\n' | grep -qx "${INSTALL_DIR}"; then
            _done "\$PATH   $(_bc_rgb_seq 40 fg)${INSTALL_DIR} present${RC}"
        else
            _warn "${INSTALL_DIR} not in \$PATH"
            printf '%b\n' "   ${DIM}Add to your .zshrc:${RC}  ${BOLD}export PATH=\"\$HOME/.local/bin:\$PATH\"${RC}"
        fi

        # ── verify .zshrc eval block ──────────────────────────────────────────
        if [[ -f "${ZSHRC}" ]] && grep -qF "bashcat --env" "${ZSHRC}"; then
            _done "Shell integration present in $(_bc_rgb_seq 40 fg)${ZSHRC}${RC}"
        else
            _warn "Shell integration missing from ${ZSHRC}"
            printf '%b\n' "   ${DIM}Add manually:${RC}  ${BOLD}eval \"\$(bashcat --env)\"${RC}"
        fi

        # ── run help page ─────────────────────────────────────────────────────
        _section 10 "HELP"
        printf '\n'
        "${_found_path}" -h
        printf '\n'

        exit 0
    fi
}


# ════ BASHCAT GRADIENT ENGINE (transplanted verbatim) ═══════════════════════════════════════════════ #

SPREAD=3.0
FREQ=0.1
SEED=$((RANDOM))
ANGLE=$((RANDOM % 360))

_PY='
import sys, re, math

spread       = float(sys.argv[1])
freq         = float(sys.argv[2])
seed         = float(sys.argv[3])
angle_deg    = float(sys.argv[4])
animate      = int(sys.argv[5])
frames       = int(sys.argv[6])
aspeed       = float(sys.argv[7])
mode         = int(sys.argv[8])
ansi_preview = int(sys.argv[9])

TAU   = 2 * math.pi
sin_a = math.sin(math.radians(angle_deg))
cos_a = math.cos(math.radians(angle_deg))

ANSI_RE = re.compile(
    r"\x1b(?:\[[0-?]*[ -/]*[@-~]"
    r"|\][^\x07\x1b]*(?:\x07|\x1b\\)"
    r"|.)"
)

def rainbow(i):
    r = int(math.sin(freq * i)             * 127 + 128)
    g = int(math.sin(freq * i + TAU/3)    * 127 + 128)
    b = int(math.sin(freq * i + 2*TAU/3)  * 127 + 128)
    return r, g, b

def colour_ch(ch, r, g, b):
    if mode == 2:
        return f"\x1b[48;2;{r};{g};{b}m\x1b[38;2;{255-r};{255-g};{255-b}m{ch}\x1b[0m"
    else:
        return f"\x1b[38;2;{r};{g};{b}m{ch}"

def colourise(lines, base_seed):
    out = []
    for row, line in enumerate(lines):
        toks = ANSI_RE.split(line)
        seqs = ANSI_RE.findall(line)
        parts = []
        for k, t in enumerate(toks):
            parts.append(("t", t))
            if k < len(seqs):
                parts.append(("a", seqs[k]))
        col = 0
        for kind, chunk in parts:
            if kind == "a":
                out.append(chunk)
            else:
                for ch in chunk:
                    i = base_seed + row * sin_a + (col / spread) * cos_a
                    r, g, b = rainbow(i)
                    out.append(colour_ch(ch, r, g, b))
                    col += 1
        out.append("\x1b[0m\n")
    return "".join(out)

if hasattr(sys.stdin, "buffer"):
    raw_lines = sys.stdin.buffer.read().decode("utf-8", errors="replace").splitlines()
else:
    raw_lines = sys.stdin.read().splitlines()

coloured = colourise(raw_lines, seed)
sys.stdout.write(coloured)
sys.stdout.flush()
'

# ════ PILL COLOUR HELPERS (transplanted verbatim) ═══════════════════════════════════════════════════ #

# _bc_rgb_seq <offset> <fg|bg>
_bc_rgb_seq() {
    python3 -c "
import math
freq=$FREQ; i=float($SEED)+float('$1'); TAU=2*math.pi
r=int(math.sin(freq*i)*127+128)
g=int(math.sin(freq*i+TAU/3)*127+128)
b=int(math.sin(freq*i+2*TAU/3)*127+128)
lum = 0.299*r + 0.587*g + 0.114*b
if lum < 100:
    scale = 100.0 / max(lum, 1)
    r=min(255,int(r*scale)); g=min(255,int(g*scale)); b=min(255,int(b*scale))
code='38' if '$2'=='fg' else '48'
print(f'\x1b[{code};2;{r};{g};{b}m', end='')
"
}

# _bc_str <mode> <seed> <text> [spread]
_bc_str() {
    local _mode="$1" _seed="$2" _spread="${4:-3.0}"
    shift 2
    local _text="$1"
    printf '%s' "$_text" | python3 -u -c "$_PY" \
        "$_spread" "$FREQ" "$SEED" "$ANGLE" "0" "1" "20" "$_mode" "0" \
        | tr -d '\n' | sed 's/\x1b\[0m$//'
}

# ════ PILL SYSTEM (transplanted verbatim) ═══════════════════════════════════════════════════════════ #

RC=$'\e[0m'
BOLD=$'\e[1m'
DIM=$'\e[2m'
ITL=$'\e[3m'
RCFX=$'\e[22;23m'

# Grey pills — for section labels (CLONING, INSTALLING, etc.)
_GPL=$'\e[0;38;5;239m◢\e[39;1;1:2;3;48;5;239m '
_GPR=$'\e[0;38;5;239m◤\e[0m'

_mk_pill() {
    local _c _cbg
    _c=$(_bc_rgb_seq 0 fg)
    _cbg=$(_bc_rgb_seq 0 bg)
    _PL="${_c}◢"$'\e[39;1;1:2;3;38;5;239m'"${_cbg}"
    _PR=$'\e[0m'"${_c}◤"
    _SPL=$'\e[39;48;5;239m'"${_c}◤"$'\e[0;1;1:2;3;48;5;239m'"${_c}"
    _SPR=$'\e[0;38;5;239m◤\e[0m'
}

# ════ INSTALLER STATUS PRINTERS ═════════════════════════════════════════════════════════════════════ #
#
# Section pills use the bashcat grey pill (_GPL/_GPR) with _bc_rgb_seq coloured labels —
# exactly as used in the OPTIONS / EXAMPLE / SHELL INTEGRATION sections of bashcat -h.
# Status lines (info / done / fail / warn) use subordinate indented text with gradient accents.

_section() {
    # Grey pill section header — matches bashcat usage() style
    local _offset="$1" _label="$2"
    local _F
    _F=$(_bc_rgb_seq "$_offset" fg)
    printf '\n%b\n' "${_GPL}${_F}${_label} ${_GPR}${RC}"
}

_info() {
    local _F
    _F=$(_bc_rgb_seq 30 fg)
    printf '%b\n' "   ${_F}›${RC} $1"
}

_done() {
    local _F
    _F=$(_bc_rgb_seq 10 fg)
    printf '%b\n' "   ${_F}✔${RC} $1"
}

_fail() {
    printf '%b\n' "\n   \e[38;5;196m✘${RC} $1" >&2
}

_warn() {
    printf '%b\n' "   \e[38;5;226m!${RC} $1"
}

# ════ BANNER ════════════════════════════════════════════════════════════════════════════════════════ #

print_banner() {
    printf '%s\n' '' \
'  /███████   /██████   /██████  /██   /██  /██████   /██████  /████████' \
' | ██__  ██ /██__  ██ /██__  ██| ██  | ██ /██__  ██ /██__  ██|__  ██__/' \
' | ██  \ ██| ██  \ ██| ██  \__/| ██  | ██| ██  \__/| ██  \ ██   | ██'   \
' | ███████ | ████████|  ██████ | ████████| ██      | ████████   | ██'    \
' | ██__  ██| ██__  ██ \____  ██| ██__  ██| ██      | ██__  ██   | ██'   \
' | ██  \ ██| ██  | ██ /██  \ ██| ██  | ██| ██    ██| ██  | ██   | ██'   \
' | ███████/| ██  | ██|  ██████/| ██  | ██|  ██████/| ██  | ██   | ██'   \
' |_______/ |__/  |__/ \______/ |__/  |__/ \______/ |__/  |__/   |__/'   \
    | python3 -u -c "$_PY" "3.0" "$FREQ" "$SEED" "$ANGLE" "0" "1" "20" "0" "0"
    printf '\n'
    _mk_pill
    local _bc_sub
    _bc_sub=$(_bc_str 0 0 "> Installer  v${VERSION}" 2.0)
    [[ $DRY_RUN -eq 1 ]] && { local _dF; _dF=$(_bc_rgb_seq 55 fg); _bc_sub="${_bc_sub}  ${RC}${DIM}[dry run]${RC}"; }
    printf '%b\n' "${_PL} BASHCAT ${_SPL} ${_bc_sub} ${_SPR}${RC}"
    printf '\n'
}

# ════ PREFLIGHT ═════════════════════════════════════════════════════════════════════════════════════ #

check_deps() {
    _section 80 "PREFLIGHT"
    local _missing=()
    for _dep in git python3; do
        if command -v "$_dep" &>/dev/null; then
            _done "${BOLD}${_dep}${RC}  $(_bc_rgb_seq 40 fg)$(command -v "$_dep")${RC}"
        else
            _missing+=("$_dep")
            _fail "Missing: ${BOLD}${_dep}${RC}"
        fi
    done
    if [[ ${#_missing[@]} -gt 0 ]]; then
        _fail "Cannot continue — install missing tools and retry"
        printf '%b\n' "   ${DIM}sudo apt install ${_missing[*]}${RC}"
        exit 1
    fi
}

# ════ CLONE ═════════════════════════════════════════════════════════════════════════════════════════ #

clone_repo() {
    _section 50 "CLONING"
    _info "Repo   $(_bc_rgb_seq 40 fg)${REPO_URL}${RC}"
    _info "Target $(_bc_rgb_seq 40 fg)${CLONE_DIR}${RC}"

    if [[ -d "${CLONE_DIR}" ]]; then
        _warn "Existing clone found — removing"
        _run "remove existing clone" rm -rf "${CLONE_DIR}"
    fi

    if [[ $DRY_RUN -eq 1 ]]; then
        _run "clone repo" git clone --depth=1 "${REPO_URL}" "${CLONE_DIR}"
        _done "Clone complete ${DIM}(simulated)${RC}"
    elif git clone --depth=1 "${REPO_URL}" "${CLONE_DIR}" 2>&1 \
            | while IFS= read -r line; do _info "${DIM}${line}${RC}"; done; [[ ${PIPESTATUS[0]} -eq 0 ]]; then
        _done "Clone complete"
    else
        _fail "git clone failed — check network and try again"
        exit 1
    fi
}

# ════ INSTALL BINARY ════════════════════════════════════════════════════════════════════════════════ #

install_binary() {
    _section 20 "INSTALLING"

    if [[ $DRY_RUN -eq 0 && ! -f "${CLONE_DIR}/${BINARY_NAME}" ]]; then
        _fail "Binary not found in clone: ${CLONE_DIR}/${BINARY_NAME}"
        exit 1
    fi

    _run "create install dir" mkdir -p "${INSTALL_DIR}"
    _run "copy binary" cp "${CLONE_DIR}/${BINARY_NAME}" "${INSTALL_DIR}/${BINARY_NAME}"
    _run "set permissions" chmod u+rwx,g+rx,o+rx "${INSTALL_DIR}/${BINARY_NAME}"

    _done "Binary  $(_bc_rgb_seq 40 fg)${INSTALL_DIR}/${BINARY_NAME}${RC}"
    if [[ $DRY_RUN -eq 0 ]]; then
        _done "Perms   $(_bc_rgb_seq 40 fg)$(stat -c '%A' "${INSTALL_DIR}/${BINARY_NAME}")${RC}"
    else
        _done "Perms   $(_bc_rgb_seq 40 fg)rwxr-xr-x ${DIM}(simulated)${RC}"
    fi

    if ! echo "$PATH" | tr ':' '\n' | grep -qx "${INSTALL_DIR}"; then
        _warn "${INSTALL_DIR} not in \$PATH"
        printf '%b\n' "   ${DIM}Add to your .zshrc:${RC}  ${BOLD}export PATH=\"\$HOME/.local/bin:\$PATH\"${RC}"
    else
        _done "\$PATH   $(_bc_rgb_seq 40 fg)${INSTALL_DIR} already present${RC}"
    fi
}

# ════ SHELL INTEGRATION ═════════════════════════════════════════════════════════════════════════════ #

wire_zshrc() {
    _section 65 "SHELL INTEGRATION"
    _info "Target  $(_bc_rgb_seq 40 fg)${ZSHRC}${RC}"

    if [[ ! -f "${ZSHRC}" ]]; then
        _warn ".zshrc not found — would create"
        _run "create .zshrc" touch "${ZSHRC}"
    fi

    if [[ $DRY_RUN -eq 0 ]] && grep -qF "bashcat --env" "${ZSHRC}"; then
        _warn "bashcat env block already present — skipping"
    elif [[ $DRY_RUN -eq 1 ]]; then
        _run_shell "append env block" "printf '\\n%s\\n%s\\n' \"${ENV_MARKER}\" \"${ENV_LINE}\" >> \"${ZSHRC}\""
        _done "Eval block would be appended to $(_bc_rgb_seq 40 fg)${ZSHRC}${RC}"
    else
        printf '\n%s\n%s\n' "${ENV_MARKER}" "${ENV_LINE}" >> "${ZSHRC}"
        _done "Appended eval block to $(_bc_rgb_seq 40 fg)${ZSHRC}${RC}"
    fi

    _info "Activate: ${BOLD}source ${ZSHRC}${RC}  ${DIM}(or open a new terminal)${RC}"
}

# ════ CLEANUP ═══════════════════════════════════════════════════════════════════════════════════════ #

cleanup() {
    _section 90 "CLEANUP"
    _run "remove temp clone" rm -rf "${CLONE_DIR}"
    _done "Removed $(_bc_rgb_seq 40 fg)${CLONE_DIR}${RC}"
}

# ════ SUMMARY ═══════════════════════════════════════════════════════════════════════════════════════ #

print_summary() {
    local _F _bc_cmd
    _mk_pill
    _F=$(_bc_rgb_seq 0 fg)
    _bc_cmd=$(_bc_str 0 0 'bashcat -h' 1.5)

    local _summary_label
    [[ $DRY_RUN -eq 1 ]] && _summary_label="dry run complete" || _summary_label="bashcat v${VERSION} installed"
    printf '\n%b\n' "${_GPL}${_F}DONE ${_GPR}  $(_bc_str 0 20 "${_summary_label}" 2.5)${RC}"
    printf '\n'
    printf '%b\n' "   ${DIM}Help:${RC}         ${_bc_cmd}${RC}"
    printf '%b\n' "   ${DIM}Rainbow pipe:${RC} ${ITL}echo 'hello world' | $(_bc_rgb_seq 0 fg)bashcat${RC}"
    printf '%b\n' "   ${DIM}Shell vars:${RC}   ${BOLD}eval \"\$(bashcat --env)\"${RC}  ${DIM}— auto-loaded on next login${RC}"
    printf '\n'
}

# ════ UNINSTALL ═════════════════════════════════════════════════════════════════════════════════════ #

uninstall() {
    _section 10 "UNINSTALLING"
    local _bin="${INSTALL_DIR}/${BINARY_NAME}"
    local _removed=0

    # ── remove binary ─────────────────────────────────────────────────────────
    if [[ -f "${_bin}" ]]; then
        _run "remove binary" rm -f "${_bin}"
        _done "Removed binary $(_bc_rgb_seq 40 fg)${_bin}${RC}"
        _removed=1
    else
        _warn "Binary not found at $(_bc_rgb_seq 40 fg)${_bin}${RC} — skipping"
    fi

    # ── remove .zshrc eval block (marker + eval line) ─────────────────────────
    if [[ -f "${ZSHRC}" ]] && grep -qF "bashcat --env" "${ZSHRC}"; then
        if [[ $DRY_RUN -eq 1 ]]; then
            _run_shell "strip bashcat block from .zshrc" \
                "grep -n 'bashcat' \"${ZSHRC}\""
            _done "Would strip bashcat eval block from $(_bc_rgb_seq 40 fg)${ZSHRC}${RC}"
        else
            # Remove any line containing the ENV_MARKER and any line containing 'bashcat --env'
            local _tmp
            _tmp=$(mktemp)
            grep -v -e "${ENV_MARKER}" -e 'bashcat --env' -e '╌╼ Bashcat' "${ZSHRC}" > "${_tmp}"
            mv "${_tmp}" "${ZSHRC}"
            _done "Removed bashcat eval block from $(_bc_rgb_seq 40 fg)${ZSHRC}${RC}"
        fi
        _removed=1
    else
        _warn "No bashcat eval block found in $(_bc_rgb_seq 40 fg)${ZSHRC}${RC} — skipping"
    fi

    # ── summary ───────────────────────────────────────────────────────────────
    local _F
    _mk_pill
    _F=$(_bc_rgb_seq 0 fg)
    if [[ $_removed -eq 1 ]]; then
        printf '\n%b\n\n' "${_GPL}${_F}DONE ${_GPR}  $(_bc_str 0 20 "bashcat uninstalled" 2.5)${RC}"
    else
        printf '\n%b\n\n' "${_GPL}${_F}DONE ${_GPR}  $(_bc_str 0 20 "nothing to remove" 2.5)${RC}"
    fi
    exit 0
}

# ════ ENTRYPOINT ════════════════════════════════════════════════════════════════════════════════════ #

clear
print_banner
[[ $UNINSTALL -eq 1 ]] && { check_deps; uninstall; }
check_deps
check_existing
clone_repo
install_binary
wire_zshrc
cleanup
print_summary
