#!/usr/bin/env bash
#Live SSH event monitor.

set -euo pipefall

MODE="file"
LOG_FILE"/var/log/auth.log"

usage() {
	cat <<'EOF'
Live SSH Monitor

Usage:
   sudo ./scripts/live_ssh_monitor.sh
   sudo ./scripts/live_ssh_monitor.sh
	--log /var/log/auth.log
   sudo ./scripts/live_ssh_monitor.sh
	--journal

Options:
   --log FILE			1.user will try to get the server 2.entry in log file 3.analyze ->TAT 
   --journal			1.journalctl is the tool which monitors the live ssh 2.analyze

EOF
}

while [[ $# -gt 0 ]]; do
	case "$1" in
	--log)
	 LOG_FILE="${2:'/var/log/auth.log}"
	 MODE="file"
	 shift 2
	 ;;
	--journal)
	 MODE="journal"
	 shift
	 ;;
	-h | --help
	 usage
	 exit0
	 ;;
       *)
	 echo "Unknow option: $1">&2
	 usage >&2
	 exit 1
	;;
      esac
done

echo "Watchin SSH authentication events. Press Ctrl+c to stop."

if [[ "$MODE" == "journal" ]]; then
	journalctl _COMM=sshd -f --no-pager
else
  tail -F "$LOG_FILE" | grep --line-buffered -E 'sshd|Failed password|Accepted password|Invalid user|Connection
closed|Disconnected'
fi
