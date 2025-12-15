#!/usr/bin/env bash

# Installation script for Vagrant Manager
# Sets up alias and installs script to PATH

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

# Function to detect the user's shell
detect_shell() {
	if [ -n "$ZSH_VERSION" ]; then
		echo "zsh"
	elif [ -n "$BASH_VERSION" ]; then
		echo "bash"
	else
		# Check what shell the user is using by default
		case "$SHELL" in
		*/zsh)
			echo "zsh"
			;;
		*/bash)
			echo "bash"
			;;
		*)
			echo "unknown"
			;;
		esac
	fi
}

# Function to get the shell config file
get_shell_config() {
	local shell_type=$1
	case "$shell_type" in
	"zsh")
		echo "$HOME/.zshrc"
		;;
	"bash")
		echo "$HOME/.bashrc"
		;;
	*)
		echo ""
		;;
	esac
}

# Function to install the script to PATH
install_to_path() {
	local script_path=$1
	local install_dir="/usr/local/bin"

	# Check if we have permissions to install to system directory
	if [ -w "$install_dir" ]; then
		sudo cp "$script_path" "$install_dir/vagrant_manager"
		sudo chmod +x "$install_dir/vagrant_manager"
		print_message $GREEN "Successfully installed vagrant_manager to $install_dir"
		echo "You can now use the command 'vagrant_manager' from anywhere."
		return 0
	else
		# Try to install to user-specific directory
		install_dir="$HOME/.local/bin"
		mkdir -p "$install_dir"
		cp "$script_path" "$install_dir/vagrant_manager"
		chmod +x "$install_dir/vagrant_manager"

		# Add to PATH if not already there
		if [[ ":$PATH:" != *":$install_dir:"* ]]; then
			echo "export PATH=\"\$PATH:$install_dir\"" >>"$HOME/.bashrc" 2>/dev/null || true
			echo "export PATH=\"\$PATH:$install_dir\"" >>"$HOME/.zshrc" 2>/dev/null || true
			print_message $YELLOW "Added $install_dir to PATH. Please run 'source ~/.bashrc' or 'source ~/.zshrc' or restart your terminal."
		fi

		print_message $GREEN "Successfully installed vagrant_manager to $install_dir"
		echo "You can now use the command 'vagrant_manager' from anywhere."
		return 0
	fi
}

# Function to setup alias
setup_alias() {
	local shell_type=$1
	local shell_config=$2
	local alias_name="vg"

	if [ -z "$shell_config" ] || [ ! -f "$shell_config" ]; then
		print_message $RED "Shell config file not found: $shell_config"
		print_message $YELLOW "Please add the following alias manually to your shell configuration:"
		echo "alias vg='vagrant_manager'"
		return 1
	fi

	# Check if alias already exists
	if grep -q "^alias $alias_name=" "$shell_config"; then
		print_message $YELLOW "Alias $alias_name already exists in $shell_config"
		return 0
	fi

	# Add the alias to the shell config
	echo "" >>"$shell_config"
	echo "# Vagrant Manager alias" >>"$shell_config"
	echo "alias $alias_name='vagrant_manager'" >>"$shell_config"

	print_message $GREEN "Added alias '$alias_name' to $shell_config"
	print_message $BLUE "You can now use '$alias_name' instead of 'vagrant_manager'"
	print_message $YELLOW "Run 'source $shell_config' or restart your terminal to use the alias immediately"

	return 0
}

# Function to display manual setup instructions
manual_setup_instructions() {
	print_message $YELLOW "Manual setup required:"
	echo "1. Copy the script to a directory in your PATH (e.g., /usr/local/bin or ~/.local/bin)"
	echo "2. Make it executable: chmod +x vagrant_manager"
	echo "3. Add an alias to your shell config (~/.bashrc, ~/.zshrc, etc.):"
	echo "   alias vg='vagrant_manager'"
	echo "4. Run 'source ~/.bashrc' (or ~/.zshrc) or restart your terminal"
}

# Main installation process
main() {
	print_message $BLUE "Vagrant Manager Installation Script"
	echo ""

	# Get the directory of this script
	SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
	VAGRANT_MANAGER_SCRIPT="$SCRIPT_DIR/vagrant_manager.sh"

	if [ ! -f "$VAGRANT_MANAGER_SCRIPT" ]; then
		print_message $RED "Error: vagrant_manager.sh not found in the same directory as this installer."
		print_message $YELLOW "Please ensure both scripts are in the same directory."
		exit 1
	fi

	# Detect shell and get config file
	SHELL_TYPE=$(detect_shell)
	SHELL_CONFIG=$(get_shell_config "$SHELL_TYPE")

	print_message $BLUE "Detected shell: $SHELL_TYPE"
	print_message $BLUE "Shell config file: $SHELL_CONFIG"

	# Install to PATH
	print_message $BLUE "Installing vagrant_manager to PATH..."
	install_to_path "$VAGRANT_MANAGER_SCRIPT"

	# Setup alias
	if [ -n "$SHELL_CONFIG" ]; then
		print_message $BLUE "Setting up alias..."
		setup_alias "$SHELL_TYPE" "$SHELL_CONFIG"
	else
		print_message $YELLOW "Could not determine shell config file. Manual setup required."
		manual_setup_instructions
	fi

	echo ""
	print_message $GREEN "Installation completed!"
	echo ""
	print_message $BLUE "Usage examples:"
	echo "  vg up       - Start the cluster"
	echo "  vg halt     - Stop the cluster"
	echo "  vg status   - Check status"
	echo "  vg --help   - Show help"
	echo ""
	print_message $YELLOW "If you encounter issues, please source your shell config or restart your terminal."
}

# Run the main function
main "$@"
