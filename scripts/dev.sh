#!/usr/bin/env bash

# Colors
GREEN='\033[0;92m'
RED='\033[0;31m'
NC='\033[0m' # No Color
SERVICE_NAME="mauricioferreira-blog"

print_message() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1" >&2
}

start_dev() {
    print_message "Starting environment..."
    docker compose up --build -d || return 1
    print_message "Server: http://localhost:1313"
}

stop_dev() {
    print_message "Stopping environment..."
    docker compose down || return 1
}

rebuild() {
    print_message "Rebuilding..."
    docker compose down || return 1
    docker compose build --no-cache || return 1
    docker compose up -d || return 1
}

logs() {
    docker compose logs -f
}

new_post() {
    local title="$*"

    if [[ -z "$title" ]]; then
        print_error "Title not specified!"
        exit 1
    fi

    # Get current date/time
    local base_path=$(date '+%Y/%m/%d')
    local timestamp=$(date '+%Y-%m-%dT%H:%M:%S%z')

    # Normalize title: lowercase, replace non-alphanumeric with hyphens
    local normalized_title=$(echo "$title" | tr '[:upper:]' '[:lower:]' | sed 's/[^a-z0-9]\+/-/g' | sed 's/^-\+\|-\+$//g')

    local new_dir="content/${base_path}/${normalized_title}"

    print_message "Creating post: ${new_dir}"

    mkdir -p "$new_dir"

    # Create the index.md file with front matter
    cat > "${new_dir}/index.md" << EOF
---
title: "${normalized_title}"
date: ${timestamp}
draft: false
description: "Post description here"
tags: []
categories: []
---

Post content here...
EOF

    print_message "New post created at ${new_dir}/index.md"
}

show_help() {
    cat << 'EOF'
Commands:
  start            - Starts the environment
  stop             - Stops the environment
  restart          - Restarts the environment
  rebuild          - Rebuilds the image
  logs             - Shows the logs
  new-post <title> - Creates a new post
  help             - Shows this help message
EOF
}

main() {
    local command="${1:-help}"
    shift 2>/dev/null || true

    case "$command" in
        start)
            start_dev
            ;;
        stop)
            stop_dev
            ;;
        restart)
            stop_dev && start_dev
            ;;
        rebuild)
            rebuild
            ;;
        logs)
            logs
            ;;
        new-post)
            new_post "$@"
            ;;
        help|--help|-h)
            show_help
            ;;
        *)
            print_error "Unknown command: $command"
            show_help
            exit 1
            ;;
    esac
}

# Trap Ctrl+C
trap 'echo -e "\nUser Interrupt"; exit 130' INT

main "$@"
