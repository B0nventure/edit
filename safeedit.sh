# 2336318
#   Edit files safely in vi, with automatic backups and a rolling log.
# ================================

# Constants
LOG_FILE="backup_log.txt"
MAX_LOG_ENTRIES=5
BACKUP_DIR="backups"

# Ensure backup directory exists
mkdir -p "$BACKUP_DIR"

# Show usage information
show_usage() {
    echo "Usage: $0 [filename]"
    echo "       $0 -r filename   # Restore backup"
    echo "       $0 -h            # Help"
    echo "If no filename is given, interactive mode is used."
		}

# Create backup and trim log
create_backup() {
    local file="$1"
    local timestamp
    timestamp=$(date -u '+%Y-%m-%dT%H:%M:%SZ')

    if [ -f "$file" ]; then
        cp "$file" "$BACKUP_DIR/${file}.bak"
        echo -e "\033[1;32mBackup created:\033[0m $file → $BACKUP_DIR/${file}.bak"
        echo "[$timestamp] Backup created: $file → $BACKUP_DIR/${file}.bak" >> "$LOG_FILE"

# Keep only last N entries
     tail -n "$MAX_LOG_ENTRIES" "$LOG_FILE" > "$LOG_FILE.tmp" && mv "$LOG_FILE.tmp" "$LOG_FILE"
     return 0
    else
       echo -e "\033[1;33mWarning:\033[0m File '$file' does not exist. No backup created."
    return 1
fi
		}

# Restore backup
restore_backup() {
	local file="$1"
	local backup_file="$BACKUP_DIR/${file}.bak"

if [ -f "$backup_file" ]; then
   cp "$backup_file" "$file"
   echo -e "\033[1;34mBackup restored:\033[0m $backup_file → $file"
else
   echo -e "\033[1;31mError:\033[0m No backup found for '$file'"

exit 1
fi
	    }

# Main script logic
main() {
	if [ $# -eq 0 ]; then
	echo "=== Safe File Editor ==="
	echo "What file do you wish to edit?"
	read -r filename
	elif [ "$1" == "-h" ]; then
	show_usage
exit 0
																			        elif [ "$1" == "-r" ]; then
																			        if [ -z "$2" ]; then
																		            echo "Error: No filename specified for restore"
																		                show_usage
	
exit 1
fi
restore_backup "$2"
exit 0
																																						        elif [ $# -eq 1 ]; then
																			        filename="$1"
	else
																																					            echo -e "\033[1;31mError:\033[0m Too many parameters provided"
																		            show_usage
exit 1
fi

# Prompt to create new file if not exists
																																					        if [ ! -f "$filename" ]; then
																			        echo "File '$filename' does not exist. Create it? (y/n)"
																			        read -r answer
																		        if [[ "$answer" =~ ^[Yy]$ ]]; then
																		            touch "$filename"
else
																	                echo "Aborted."
exit 1
fi
fi

# Backup and edit
																		        create_backup "$filename"
vi "$filename"
		    }
main "$@"

