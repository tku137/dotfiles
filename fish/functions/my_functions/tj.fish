function tj --description "Open or create the TUIOS session for the current project"
    if test (count $argv) -gt 1
        echo "Usage: tj [session-name]" >&2
        return 2
    end

    if not command -q tuios
        echo "tj: tuios not found in PATH" >&2
        return 127
    end

    set -l project (command git rev-parse --show-toplevel 2>/dev/null | string collect)
    if test -z "$project"
        set project "$PWD"
    end

    set -l session $argv[1]
    if not set -q session[1]
        set session (path basename -- "$project" | string lower | string replace -ar '[/:[:space:][:cntrl:]]+' '-')
    end
    if test -z "$session"; or string match -qr '[/:[:cntrl:]]' -- "$session"
        echo "tj: invalid session name" >&2
        return 2
    end

    if test "$TUIOS_ENV" = 1
        command tuios switch-session --create --cwd "$project" -- "$session"
    else
        if not command tuios session-info --session "$session" >/dev/null 2>&1
            set -l result (command tuios new --detach --cwd "$project" -- "$session" 2>&1)
            # Starting the daemon or a second tj can restore or create the session first.
            if test $status -ne 0; and not command tuios session-info --session "$session" >/dev/null 2>&1
                printf '%s\n' $result >&2
                return 1
            end
        end
        command tuios attach -- "$session"
    end
end
