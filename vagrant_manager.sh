#!/usr/bin/env bash

# Vagrant Cluster Manager Script
# Allows management of Vagrant cluster from any directory
# Supports commands: up, halt, status, reload, destroy

set -e # Exit immediately if a command exits with a non-zero status

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Function to print colored output
print_message() {
	local color=$1
	local message=$2
	echo -e "${color}${message}${NC}"
}

# Function to print usage information
usage() {
	print_message $BLUE "Usage: $(basename "$0") [command]"
	echo ""
	print_message $BLUE "Available commands:"
	echo "  up       - Start the Vagrant cluster"
	echo "  halt     - Stop the Vagrant cluster"
	echo "  status   - Show cluster status"
	echo "  reload   - Restart the Vagrant cluster"
	echo "  destroy  - Destroy the Vagrant cluster"
	echo "  --help   - Show this help message"
	echo ""
	print_message $YELLOW "Example usage: $(basename "$0") up"
}

# Function to find the Vagrant project directory
find_vagrant_dir() {
	local current_dir=$(pwd)
	local search_dir="$current_dir"

	# Traverse up the directory tree to find Vagrantfile
	while [ "$search_dir" != "/" ]; do
		if [ -f "$search_dir/Vagrantfile" ] || [ -f "$search_dir/vagrantfile" ]; then
			echo "$search_dir"
			return 0
		fi
		search_dir=$(dirname "$search_dir")
	done

	# If not found in parent directories, check common locations
	# Try common project locations
	local possible_dirs=("$HOME/Workspace/vagrant-k8s-cluster" "$HOME/vagrant-k8s-cluster" "/opt/vagrant-k8s-cluster")
	for dir in "${possible_dirs[@]}"; do
		if [ -d "$dir" ] && ([ -f "$dir/Vagrantfile" ] || [ -f "$dir/vagrantfile" ]); then
			echo "$dir"
			return 0
		fi
	done

	print_message $RED "Error: Vagrantfile not found in current directory or parent directories."
	print_message $YELLOW "Please ensure you are in or under the Vagrant project directory, or the script can find it in common locations."
	return 1
}

# Function to check if vagrant is installed
check_vagrant_installed() {
	if ! command -v vagrant &>/dev/null; then
		print_message $RED "Error: vagrant is not installed or not in PATH."
		print_message $YELLOW "Please install Vagrant first: https://www.vagrantup.com/downloads"
		exit 1
	fi
}

# Main function to execute vagrant command
execute_vagrant_command() {
	local cmd=$1
	local vagrant_dir

	# Find the Vagrant project directory
	vagrant_dir=$(find_vagrant_dir)
	if [ $? -ne 0 ]; then
		exit 1
	fi

	# Store current directory to return later
	local current_dir=$(pwd)

	print_message $BLUE "Found Vagrant project in: $vagrant_dir"
	print_message $BLUE "Changing to directory: $vagrant_dir"

	# Change to the Vagrant project directory
	cd "$vagrant_dir" || exit 1

	# Execute the appropriate vagrant command
	case "$cmd" in
	"up")
		print_message $GREEN "Starting Vagrant cluster..."
		vagrant up
		;;
	"halt")
		print_message $YELLOW "Stopping Vagrant cluster..."
		vagrant halt
		;;
	"status")
		print_message $BLUE "Checking cluster status..."
		vagrant status
		;;
	"reload")
		print_message $YELLOW "Reloading Vagrant cluster..."
		vagrant reload
		;;
	"destroy")
		print_message $RED "Destroying Vagrant cluster..."
		vagrant destroy --force
		;;
	*)
		print_message $RED "Error: Unknown command '$cmd'"
		usage
		exit 1
		;;
	esac

	# Return to the original directory
	cd "$current_dir" || exit 1
	print_message $GREEN "Returned to original directory: $current_dir"
}

# Check if argument is provided
if [ $# -eq 0 ]; then
	usage
	exit 1
fi

# Process the command
case "$1" in
"up" | "halt" | "status" | "reload" | "destroy")
	check_vagrant_installed
	execute_vagrant_command "$1"
	;;
"--help" | "-h")
	usage
	;;
*)
	print_message $RED "Error: Unknown command '$1'"
	usage
	exit 1
	;;
esac
