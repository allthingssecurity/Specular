# Statehound takes TLC's command line and runs the everystate engine, with guided hunters next to the
# exhaustive search. It finds the everystate next to its own binary before looking on PATH.
prepare_backend() {
    CHECKER_NAME=Statehound
    if [ "$CONTINUE_ON_ERROR" = true ]; then
        echo "Error: Statehound does not support -C yet. Omit -C, or use --checker=tlc."
        return 1
    fi
    prepare_native || return 1
    if [ "$CHECKPOINT_MINUTES" -gt 0 ]; then
        echo "Error: Statehound does not checkpoint yet. Use -k 0."
        return 1
    fi
    # Each hunter is one more process. Statehound runs none when it writes a JSON trace or simulates.
    # Pin the count so it runs exactly the hunters reserved here.
    local hunters=0
    if [ -z "$JSON_DUMPTRACE" ] && [ "$SIMULATE_MODE" != true ]; then
        hunters="${STATEHOUND_HUNTERS:-}"
        if [ -z "$hunters" ]; then
            hunters=1
            if [[ "$CHECKER_WORKERS" =~ ^[0-9]+$ ]] && [ "$CHECKER_WORKERS" -ge 2 ]; then
                hunters=2
            fi
        elif ! [[ "$hunters" =~ ^[0-9]+$ ]]; then
            echo "Error: STATEHOUND_HUNTERS must be a non-negative integer (got '$hunters')."
            return 1
        fi
    fi
    hunters=$((10#$hunters))
    export STATEHOUND_HUNTERS="$hunters"
    if ! [[ "$CHECKER_WORKERS" =~ ^[1-9][0-9]*$ ]]; then
        return 0
    fi
    # With -w auto the hunters share the CPUs with the search; an explicit count is the search alone.
    if [ "$WORKERS" = auto ] && [ "$CHECKER_WORKERS" -gt "$hunters" ]; then
        CHECKER_WORKERS=$((CHECKER_WORKERS - hunters))
    fi
    RESOLVED_WORKERS=$((CHECKER_WORKERS + hunters))
}
