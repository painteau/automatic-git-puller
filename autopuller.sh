#!/bin/bash

# ============================================
# Automatic Git Puller - Unix/Linux/macOS
# ============================================

# Color definitions for better readability
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

# Configuration
CONFIG_FILE="root_folder.txt"
DRY_RUN=false
VERBOSE=false

# Statistics
SUCCESS_COUNT=0
ERROR_COUNT=0
SKIP_COUNT=0
START_TIME=$(date +%s)

# Parse command line arguments
while [[ $# -gt 0 ]]; do
    case $1 in
        --dry-run|-d)
            DRY_RUN=true
            shift
            ;;
        --verbose|-v)
            VERBOSE=true
            shift
            ;;
        --help|-h)
            echo "Usage: $0 [OPTIONS]"
            echo ""
            echo "Options:"
            echo "  --dry-run, -d    Show what would be done without making changes"
            echo "  --verbose, -v    Show detailed output"
            echo "  --help, -h       Show this help message"
            echo ""
            echo "Configuration:"
            echo "  Create a 'root_folder.txt' file with the path to your repositories directory"
            exit 0
            ;;
        *)
            echo -e "${RED}Error: Unknown option '$1'${NC}"
            echo "Use --help for usage information"
            exit 1
            ;;
    esac
done

# Print colored message
print_msg() {
    local color=$1
    local message=$2
    echo -e "${color}${message}${NC}"
}

# Check if root_folder.txt exists
if [ ! -f "$CONFIG_FILE" ]; then
    print_msg "$RED" "✗ Error: $CONFIG_FILE not found!"
    print_msg "$YELLOW" "  Please create $CONFIG_FILE with the path to your repositories directory"
    exit 1
fi

# Read and trim the root folder path
root_folder=$(cat "$CONFIG_FILE" | tr -d '\r' | sed 's/^[[:space:]]*//;s/[[:space:]]*$//')

# Check if root folder exists
if [ ! -d "$root_folder" ]; then
    print_msg "$RED" "✗ Error: Root folder '$root_folder' does not exist!"
    print_msg "$YELLOW" "  Please verify the path in $CONFIG_FILE"
    exit 1
fi

# Header
echo ""
print_msg "$CYAN" "╔════════════════════════════════════════════╗"
print_msg "$CYAN" "║     Automatic Git Repository Puller       ║"
print_msg "$CYAN" "╚════════════════════════════════════════════╝"
echo ""

if [ "$DRY_RUN" = true ]; then
    print_msg "$YELLOW" "🔍 DRY RUN MODE - No changes will be made"
    echo ""
fi

print_msg "$BLUE" "📁 Root folder: $root_folder"
print_msg "$BLUE" "⏰ Started at: $(date '+%Y-%m-%d %H:%M:%S')"
echo ""
print_msg "$CYAN" "────────────────────────────────────────────"
echo ""

# Count total git repositories
total_repos=$(find "$root_folder" -maxdepth 2 -type d -name ".git" 2>/dev/null | wc -l)
print_msg "$BLUE" "Found $total_repos Git repositories"
echo ""

# Iterate over each directory within the root folder
for dir in "$root_folder"/*/; do
    # Remove trailing slash
    dir="${dir%/}"
    repo_name=$(basename "$dir")

    if [ -d "$dir/.git" ]; then
        print_msg "$CYAN" "▶ Processing: $repo_name"

        if [ "$DRY_RUN" = true ]; then
            print_msg "$YELLOW" "  [DRY RUN] Would fetch and pull: $dir"
            ((SUCCESS_COUNT++))
        else
            cd "$dir" || {
                print_msg "$RED" "  ✗ Failed to enter directory"
                ((ERROR_COUNT++))
                continue
            }

            # Get current branch
            current_branch=$(git rev-parse --abbrev-ref HEAD 2>/dev/null)

            if [ "$VERBOSE" = true ]; then
                print_msg "$BLUE" "  Branch: $current_branch"
            fi

            # Fetch changes
            if git fetch origin 2>&1 | grep -q "error\|fatal"; then
                print_msg "$RED" "  ✗ Failed to fetch from origin"
                ((ERROR_COUNT++))
                cd - > /dev/null
                continue
            fi

            # Check if there are updates
            LOCAL=$(git rev-parse @ 2>/dev/null)
            REMOTE=$(git rev-parse @{u} 2>/dev/null)

            if [ "$LOCAL" = "$REMOTE" ]; then
                print_msg "$GREEN" "  ✓ Already up-to-date"
                ((SUCCESS_COUNT++))
            else
                # Pull changes
                pull_output=$(git pull 2>&1)
                pull_status=$?

                if [ $pull_status -eq 0 ]; then
                    # Check if files were updated
                    if echo "$pull_output" | grep -q "files changed\|file changed"; then
                        files_changed=$(echo "$pull_output" | grep -o '[0-9]* file[s]* changed' | head -1)
                        print_msg "$GREEN" "  ✓ Successfully updated ($files_changed)"
                    else
                        print_msg "$GREEN" "  ✓ Successfully updated"
                    fi
                    ((SUCCESS_COUNT++))
                else
                    print_msg "$RED" "  ✗ Failed to pull changes"
                    if [ "$VERBOSE" = true ]; then
                        echo "$pull_output" | sed 's/^/    /'
                    fi
                    ((ERROR_COUNT++))
                fi
            fi

            cd - > /dev/null
        fi
    else
        if [ "$VERBOSE" = true ]; then
            print_msg "$YELLOW" "⊘ Skipping: $repo_name (not a Git repository)"
        fi
        ((SKIP_COUNT++))
    fi

    echo ""
done

# Calculate duration
END_TIME=$(date +%s)
DURATION=$((END_TIME - START_TIME))
MINUTES=$((DURATION / 60))
SECONDS=$((DURATION % 60))

# Summary
print_msg "$CYAN" "════════════════════════════════════════════"
print_msg "$CYAN" "                 SUMMARY                    "
print_msg "$CYAN" "════════════════════════════════════════════"
echo ""
print_msg "$GREEN" "✓ Successful: $SUCCESS_COUNT"
print_msg "$RED" "✗ Errors:     $ERROR_COUNT"
print_msg "$YELLOW" "⊘ Skipped:    $SKIP_COUNT"
echo ""
print_msg "$BLUE" "⏱  Duration: ${MINUTES}m ${SECONDS}s"
print_msg "$BLUE" "⏰ Completed at: $(date '+%Y-%m-%d %H:%M:%S')"
echo ""

# Exit with appropriate status
if [ $ERROR_COUNT -gt 0 ]; then
    print_msg "$YELLOW" "⚠  Completed with errors"
    exit 1
else
    print_msg "$GREEN" "✓ All operations completed successfully!"
    exit 0
fi
