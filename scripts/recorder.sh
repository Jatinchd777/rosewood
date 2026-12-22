#!/bin/bash
case "$1" in
  start)
    output="$2"
    fps="${3:-60}"
    audio="${4:-true}"
    if [[ -z "$output" ]]; then
      echo "missing output path" >&2
      exit 1
    fi
    mkdir -p "$(dirname "$output")"
    args=(-w screen -c mp4 -o "$output")
    if [[ "$fps" =~ ^[0-9]+$ ]]; then
      args+=(-f "$fps")
    fi
    if [[ "$audio" == "true" ]]; then
      args+=(-a default_output)
    fi
    nohup gpu-screen-recorder "${args[@]}" &>/dev/null &
    echo $! > /tmp/qs_rec_pid
    echo "1" > /tmp/qs_rec_state
    ;;
  stop)
    if [[ -f /tmp/qs_rec_pid ]]; then
      pid=$(cat /tmp/qs_rec_pid)
      kill -SIGINT "$pid" 2>/dev/null
      rm -f /tmp/qs_rec_pid
    fi
    echo "0" > /tmp/qs_rec_state
    ;;
  state)
    cat /tmp/qs_rec_state 2>/dev/null || echo "0"
    ;;
  running)
    if [[ -f /tmp/qs_rec_pid ]]; then
      pid=$(cat /tmp/qs_rec_pid)
      kill -0 "$pid" 2>/dev/null && echo "1" || echo "0"
    else
      echo "0"
    fi
    ;;
  cleanup)
    rm -f /tmp/qs_rec_pid /tmp/qs_rec_state
    ;;
esac
