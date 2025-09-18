# BASH GLOBAL HISTORY ENTRIES
# The following makes it so that all bash commands are logged to a single file and a SQLite database.

# -----------------------------
# Paths
# -----------------------------
export ZSH_COMMAND_DB="$HOME/bash_commands.sqlite"
export ZSH_COMMAND_LOG="$HOME/.zsh_all_history"

# Ensure SQLite database exists and has the correct table
if [ ! -f "$ZSH_COMMAND_DB" ]; then
	sqlite3 "$ZSH_COMMAND_DB" <<EOF
CREATE TABLE IF NOT EXISTS commands (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  timestamp TEXT,
  cwd TEXT,
  command TEXT,
  exit_code INTEGER
);
EOF
fi

# -----------------------------
# Functions
# -----------------------------
# Log to plain text file
log_command() {
	echo "$(date +"%Y-%m-%d %I:%M:%S %p") | $PWD | $1" >>"$ZSH_COMMAND_LOG"
}

# Log to SQLite database synchronously
log_command_db() {
	local timestamp=$(date +%Y-%m-%dT%H:%M:%S%z)
	local cwd=$PWD
	local cmd="$1"
	local exit_code=$2

	sqlite3 "$ZSH_COMMAND_DB" <<EOF >/dev/null 2>&1
INSERT INTO commands (timestamp, cwd, command, exit_code)
VALUES (CURRENT_TIMESTAMP, '$cwd', '$cmd', $exit_code);
EOF
}

# Search your unified zsh command log with sensible defaults
search_history() {
	if [[ ! -f "$ZSH_COMMAND_LOG" ]]; then
		echo "No history file found at $ZSH_COMMAND_LOG"
		return 1
	fi

	if [[ $# -eq 0 ]]; then
		echo "Usage: search_history <pattern>"
		return 1
	fi

	grep --color=always -i -n "$@" "$ZSH_COMMAND_LOG"
}

# -----------------------------
# Hooks
# -----------------------------
preexec() {
	LAST_CMD="$1"
}

precmd() {
	local ec=$?
	if [[ -n "$LAST_CMD" ]]; then
		log_command "$LAST_CMD" "$ec"
		log_command_db "$LAST_CMD" "$ec"
		unset LAST_CMD
	fi
}
