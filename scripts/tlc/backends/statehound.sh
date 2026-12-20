# Statehound takes TLC's command line and runs the everystate engine, with guided hunters next to the
# exhaustive search.
prepare_backend() {
    CHECKER_NAME=Statehound
    if [ "$CONTINUE_ON_ERROR" = true ]; then
        echo "Error: Statehound does not support -C yet. Omit -C, or use --checker=tlc."
        return 1
    fi
    prepare_native || return 1
    # Statehound looks for everystate on PATH. Prefer the one installed next to the selected binary.
    if [ -z "${STATEHOUND_EVERYSTATE:-}" ]; then
        local engine
        engine="$(dirname "${CHECKER_CMD[0]}")/everystate"
        if [ -f "$engine" ] && [ -x "$engine" ]; then
            export STATEHOUND_EVERYSTATE="$engine"
        fi
    fi
}
