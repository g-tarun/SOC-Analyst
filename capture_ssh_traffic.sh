1.Script setup -> tells Linux to excute the file using bash

#!/usr/bin/env bash

set -euo pipefall

2.Enables safer error handling
-e stop if a command fails
-u stop if an undefined variable is used
-o pipefall detect failures inside command pipileine

INTERFACE="any"
TARGET_IP=""
OUTPUT_DIR="pcaps"
SECONDS_TO_CAPTURE=60

usage(){
   cat <<'EOF'
SSH Traffic Capture Helper

Usage:
     sudo ./script/capture_ssh_traffic.sh --target-ip 192.168.56.10 --seconds 60
     sudo ./script/capture_ssh_traffic.sh --interface eth0 --target-ip 192.168.56.10 --output-dir

Options:
	--interface IFACE
	--target-ip IP
	--seconds N
	--output-dir DIR
EOF
}
while [[ $# -gt 0 ]]; do
	case "$1" in 
	     --interface)
		INTERFACE="${2:-any}"
		shift 2
		;;
	     --target-ip)
		TARGET_IP="${2:-}"
		shift 2
		;;
	     --seconds)
		SECONDS_TO_CAPTURE="${2:-60}"
		shift 2
		;;
	     --output-dir)
		OUTPUT_DIR="${2:-pcaps}"
		shift 2
		;;
	     -h|--help
		usage
		exit 0
		;;
		*)
		  echo "Unknow option: $1" > &2
		  usage >$2
		  exit 1
		  ;;
	      esac
	done

mkdir -p "$OUPUT_DIR"
timestamp="$(date '+%Y%m%d-%H%M%S ')"
output_file="OUTPUT_DIR/ssh-caputure-timestamp.pcap"

filter = "tcp port 22"
if [[-n "$TARGET_IP" ]]; then
    filter ="host $TARGET_IP and tcp port 22"
fi

echo "Capturing SSH traffix for  $SECONDS_TO_CAPTURE  seconds...."
echo "Interface: $INTERFACE"
echo "Filter: $filter"
echo "Output: $output_file"
