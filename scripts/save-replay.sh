#!/usr/bin/env bash
# Starts, saves or stops the replay buffer of GPU Screen Recorder, see setup/flatpaks.txt.
# Made to be run by a keyboard shortcut.

set -u

SOCKET="${XDG_RUNTIME_DIR}/gsr.sock"
LOG_FILE="/tmp/gpu-screen-recorder.log"

# gsr-cli command used to query and control the running recorder.
GSR_CLI=(
    flatpak
    run
    --command=gsr-cli
    com.dec05eba.gpu_screen_recorder
    -ipc "$SOCKET"
)

# GPU Screen Recorder command used to start the replay buffer.
GSR_BIN=(
    flatpak
    run
    --command=gpu-screen-recorder
    com.dec05eba.gpu_screen_recorder
)

START_CMD=(
    "${GSR_BIN[@]}"
    -ipc "$SOCKET"
    -w portal
    -restore-portal-session yes
    -a app:Rivals2
    -k av1
    -cursor no
    -o "$HOME/Vidéos/clips"
    -r 60
    -c mp4
)

# Silverblue does not have zenity, but the Flatpak runtime of the recorder does
zenity() {
    flatpak run --command=zenity com.dec05eba.gpu_screen_recorder "$@"
}

show_error() {
    zenity --error \
        --title="GPU Screen Recorder" \
        --text="$1"
}

# Check the current recorder status.
if status_output=$("${GSR_CLI[@]}" status 2>/dev/null); then
    status="$(
        printf '%s\n' "$status_output" |
            tr '[:upper:]' '[:lower:]' |
            head -n 1
    )"
else
    status="not running"
fi

if [[ "$status" == "running" ]]; then
    "${GSR_CLI[@]}" save-replay 60 2>&1
    choice=$(
        zenity --list \
            --title="GPU Screen Recorder" \
            --text="Replay buffer is currently running." \
            --radiolist \
            --width=430 \
            --height=220 \
            --column="" \
            --column="Action" \
            TRUE "Save the last 60 seconds" \
            FALSE "Save the entire replay buffer" \
            FALSE "Stop replay buffer recording"
    )

    zenity_status=$?

    # Cancel or closing the window exits silently.
    if [[ $zenity_status -ne 0 ]]; then
        exit 0
    fi

    case "$choice" in
        "Save the last 60 seconds")
            if ! output=$("${GSR_CLI[@]}" save-replay 60 2>&1); then
                show_error "Could not save the replay:

$output"
            fi
            ;;

        "Save the entire replay buffer")
            if ! output=$("${GSR_CLI[@]}" save-replay 2>&1); then
                show_error "Could not save the replay:

$output"
            fi
            ;;

        "Stop replay buffer recording")
            if ! output=$("${GSR_CLI[@]}" stop 2>&1); then
                show_error "Could not stop the replay buffer:

$output"
            fi
            ;;
    esac

else
    choice=$(
        zenity --list \
            --title="GPU Screen Recorder" \
            --text="Replay buffer is not running." \
            --radiolist \
            --width=380 \
            --height=170 \
            --column="" \
            --column="Action" \
            TRUE "Start replay buffer recording"
    )

    zenity_status=$?

    # Cancel or closing the window exits silently.
    if [[ $zenity_status -ne 0 ]]; then
        exit 0
    fi

    if [[ "$choice" == "Start replay buffer recording" ]]; then
        mkdir -p "$HOME/Vidéos/clips"

        # Start GPU Screen Recorder in the background.
        nohup "${START_CMD[@]}" >"$LOG_FILE" 2>&1 &

        sleep 1

        # Only show an error if starting failed.
        if ! "${GSR_CLI[@]}" status >/dev/null 2>&1; then
            show_error "GPU Screen Recorder did not start.

Check the log file:

$LOG_FILE"
        fi
    fi
fi
