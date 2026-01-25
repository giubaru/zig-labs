#!/bin/bash

# Default mode
# TODO: improve docker or local execution
MODE="docker"
ACTION="run"
LAB_DIR=""
ENTRY_FILE="main.zig"

# entrypoint always main.zig

# Parsing arguments
while [[ $# -gt 0 ]]; do
    case $1 in
        --mode=*)
            MODE="${1#*=}"
            shift
            ;;
        --test)
            ACTION="test"
            MODE="docker"
            
            # Check for .zig
            if [[ -n "$2" && "$2" == *.zig ]]; then
                ENTRY_FILE="$2"
                shift 2
            else
                shift 1
            fi
            ;;
        *)
            LAB_DIR="$1"
            shift
            ;;
    esac
done

if [ -z "$LAB_DIR" ]; then
    echo "Usage: ./run_lab.sh <lab-directory> [--mode=local|docker] [--test [optional-file.zig]]"
    exit 1
fi

if [ -d "$LAB_DIR" ]; then
    TARGET_DIR="$LAB_DIR"
elif [ -d "labs/$LAB_DIR" ]; then
    TARGET_DIR="labs/$LAB_DIR"
else
    echo "Error: Directory '$LAB_DIR' does not exist (checked local and labs/)."
    exit 1
fi

# main.zig
MAIN_FILE="$TARGET_DIR/$ENTRY_FILE"

if [ ! -f "$MAIN_FILE" ]; then
    echo "Error: '$MAIN_FILE' not found."
    exit 1
fi

echo "Running Lab: $TARGET_DIR in $MODE mode (Action: $ACTION, File: $ENTRY_FILE)..."

if [ "$MODE" == "docker" ]; then
    docker build -q -t zig-labs . > /dev/null
    
    # custom command, simple run or tests
    if [ "$ACTION" == "test" ]; then
        docker run --rm -v "$(pwd):/app" zig-labs zig test "$MAIN_FILE"
    else
        docker run --rm -v "$(pwd):/app" zig-labs zig run "$MAIN_FILE"
    fi
    
elif [ "$MODE" == "local" ]; then
    if ! command -v zig &> /dev/null; then
        echo "Error: 'zig' is not installed or not in PATH."
        echo "Please install Zig or use --mode=docker"
        exit 1
    fi

    if [ "$ACTION" == "test" ]; then
        echo "Error: Testing is only supported in Docker mode."
        exit 1
    else
        zig run "$MAIN_FILE"
    fi
else
    echo "Error: Unknown mode '$MODE'. Use 'local' or 'docker'."
    exit 1
fi
