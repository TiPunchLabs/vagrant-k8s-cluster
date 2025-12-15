# Vagrant Cluster Manager

A bash script that allows you to manage your Vagrant cluster from any directory on your system.

## Features

- Control your Vagrant cluster from any directory
- Automatically finds your Vagrantfile
- Supports common Vagrant commands: `up`, `halt`, `status`, `reload`, `destroy`
- Colored output for better readability
- Easy installation with alias setup

## Installation

1. Make sure you have the following files in your project directory:
   - `vagrant_manager.sh`
   - `install_vagrant_manager.sh`

2. Run the installation script:
   ```bash
   ./install_vagrant_manager.sh
   ```

3. The installer will:
   - Copy the script to a directory in your PATH
   - Create an alias (`vg`) for easy access
   - Detect your shell (bash/zsh) and add the alias to the appropriate config file

4. After installation, restart your terminal or run:
   ```bash
   source ~/.bashrc  # or ~/.zshrc if using zsh
   ```

## Manual Installation (Alternative)

If the automatic installer doesn't work:

1. Copy `vagrant_manager.sh` to a directory in your PATH:
   ```bash
   sudo cp vagrant_manager.sh /usr/local/bin/vagrant_manager
   sudo chmod +x /usr/local/bin/vagrant_manager
   ```

2. Add an alias to your shell configuration file (`~/.bashrc` or `~/.zshrc`):
   ```bash
   alias vg='vagrant_manager'
   ```

3. Reload your shell configuration:
   ```bash
   source ~/.bashrc  # or ~/.zshrc
   ```

## Usage

After installation, you can use the following commands from any directory:

```bash
vg up          # Start the Vagrant cluster
vg halt        # Stop the Vagrant cluster
vg status      # Show cluster status
vg reload      # Restart the Vagrant cluster
vg destroy     # Destroy the Vagrant cluster
vg --help      # Show usage information
```

## How It Works

The script automatically searches for your Vagrantfile by traversing up the directory tree from your current location. If it doesn't find it in parent directories, it will try common project locations like `~/Workspace/vagrant-k8s-cluster` or `~/vagrant-k8s-cluster`.

Once found, the script temporarily changes to that directory, executes the requested Vagrant command, and then returns you to your original directory.

## Troubleshooting

- If you get "command not found" errors, make sure you've sourced your shell configuration or restarted your terminal after installation.
- If the script can't find your Vagrantfile, ensure you're running the command in a directory that's under your Vagrant project or one of the common locations.
- Verify that Vagrant is installed and accessible from your PATH.
