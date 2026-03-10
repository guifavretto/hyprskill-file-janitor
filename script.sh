#!/bin/bash

echo "File Janitor, $(date +%Y)"
echo "Powered by Bash"
echo

report() {
    local dir="$1" header="$2"
    echo "$header"
    
    local types=(tmp log py)
    
    for ext in "${types[@]}"; do
        local count=$(find "$dir" -maxdepth 1 -name "*.$ext" -type f | wc -l)
        local size=$(find "$dir" -maxdepth 1 -name "*.$ext" -type f \
                     -exec ls -l {} + 2>/dev/null | awk '{sum+=$5} END {print int(sum)}')
        echo "$count $ext file(s), with total size of $size bytes"
    done
}

clean_folder() {
    local dir="$1" filler="$2"
    echo "Cleaning $filler..."

    msg="Deleting old log files..."
    local n_logs=$(find "$dir" -maxdepth 1 -name "*.log" -type f -mtime +3 | wc -l)
    if [ "$n_logs" -gt 0 ]; then
        find "$dir" -maxdepth 1 -name "*.log" -type f -mtime +3 -delete
    fi
    echo "$msg  done! $n_logs files have been deleted"

    msg="Deleting temporary files..."
    local n_tmp=$(find "$dir" -maxdepth 1 -name "*.tmp" -type f | wc -l)
    if [ "$n_tmp" -gt 0 ]; then
        find "$dir" -maxdepth 1 -name "*.tmp" -type f -delete
    fi
    echo "$msg  done! $n_tmp files have been deleted"

    msg="Moving python files..."
    local n_py=$(find "$dir" -maxdepth 1 -name "*.py" -type f | wc -l)
    if [ "$n_py" -gt 0 ]; then
        local python_dir="$dir/python_scripts"
        mkdir -p "$python_dir"
        find "$dir" -maxdepth 1 -name "*.py" -type f -exec mv {} "$python_dir/" \;
    fi
    echo "$msg  done! $n_py files have been moved"

    echo "Clean up of $dir is complete!"
}

script_name=$(basename "$0")

if [ $# -eq 0 ] || [[ ! "$1" =~ ^(list|report|clean|help)$ ]]; then
    echo "Type $script_name help to see available options"
    exit 0
fi

case "$1" in
    "list")
        if [ $# -eq 1 ]; then
            echo "Listing files in the current directory"
            ls -A .
        else
            path="$2"
            if [ ! -e "$path" ]; then
                echo "$path is not found"
            elif [ ! -d "$path" ]; then
                echo "$path is not a directory"
            else
                echo "Listing files in $path"
                ls -A "$path"
            fi
        fi
        ;;
    "report")
        if [ $# -eq 1 ]; then
            report "." "The current directory contains:"
        else
            path="$2"
            if [ ! -e "$path" ]; then
                echo "$path is not found"
            elif [ ! -d "$path" ]; then
                echo "$path is not a directory"
            else
                report "$path" "$path contains:"
            fi
        fi
        ;;
    "clean")
        if [ $# -eq 1 ]; then
            clean_folder "." "the current directory"
        else
            path="$2"
            if [ ! -e "$path" ]; then
                echo "$path is not found"
            elif [ ! -d "$path" ]; then
                echo "$path is not a directory"
            else
                clean_folder "$path" "$path"
            fi
        fi
        ;;
    "help")
        if [ -f "file-janitor-help.txt" ]; then
            cat "file-janitor-help.txt"
        fi
        ;;
esac

