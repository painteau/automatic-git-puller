# 🔄 Automatic Git Puller

A powerful and user-friendly utility to automatically pull updates from multiple Git repositories in a specified directory. Perfect for keeping all your local projects synchronized with their remote repositories.

## ✨ Features

- 🔍 **Automatic Detection** - Finds and processes all Git repositories in a directory
- 📊 **Statistics Tracking** - Shows success/error/skip counts with a detailed summary
- 🎨 **Colored Output** - Beautiful, easy-to-read terminal output with colors
- ⏱️ **Time Tracking** - Reports execution duration and timestamps
- 🔍 **Dry Run Mode** - Preview changes without modifying repositories
- 📝 **Verbose Mode** - Get detailed information about each operation
- ⚡ **Smart Updates** - Only pulls when changes are available
- ⚠️ **Error Handling** - Robust error detection and reporting
- 💻 **Cross-Platform** - Full support for Windows (`.cmd`) and Unix-like systems (`.sh`)
- 🎯 **Branch Awareness** - Tracks current branch information
- 🛡️ **Safe Operations** - Validates paths and handles edge cases gracefully

## 📌 Prerequisites

- **Git** must be installed and accessible from the command line
  - Test with: `git --version`
- **Write permissions** in the project directory for log creation
- **Unix systems**: Bash shell (pre-installed on most Linux/macOS)
- **Windows**: Command Prompt or PowerShell (Windows 10+ recommended for color support)

## 🛠️ Setup & Installation

### Step 1: Clone or Download

```bash
git clone https://github.com/painteau/automatic-git-puller.git
cd automatic-git-puller
```

### Step 2: Configure Root Folder

Create a `root_folder.txt` file in the project directory and add the absolute path to your repositories' parent directory:

**Linux/macOS Example:**
```plaintext
/home/username/projects
```

**Windows Example:**
```plaintext
D:\MyGitProjects
```

### Step 3: Make Executable (Unix systems only)

```bash
chmod +x autopuller.sh
```

## 🚀 Usage

### Basic Usage

**Windows:**
```batch
autopuller.cmd
```

**Unix-like Systems:**
```bash
./autopuller.sh
```

### Advanced Options

Both scripts support the following command-line options:

#### 🔍 Dry Run Mode
Preview what would happen without making any changes:

```bash
# Unix
./autopuller.sh --dry-run
./autopuller.sh -d

# Windows
autopuller.cmd --dry-run
autopuller.cmd -d
```

#### 📝 Verbose Mode
Get detailed information about each repository and operation:

```bash
# Unix
./autopuller.sh --verbose
./autopuller.sh -v

# Windows
autopuller.cmd --verbose
autopuller.cmd -v
```

#### 🔗 Combining Options
Use multiple options together:

```bash
# Unix
./autopuller.sh --dry-run --verbose

# Windows
autopuller.cmd -d -v
```

#### ❓ Help
Display usage information:

```bash
# Unix
./autopuller.sh --help
./autopuller.sh -h

# Windows
autopuller.cmd --help
autopuller.cmd -h
```

## 📊 Output Example

```
╔════════════════════════════════════════════╗
║     Automatic Git Repository Puller       ║
╚════════════════════════════════════════════╝

📁 Root folder: /home/user/projects
⏰ Started at: 2025-12-12 10:30:45
────────────────────────────────────────────

Found 5 Git repositories

▶ Processing: my-website
  ✓ Already up-to-date

▶ Processing: awesome-app
  ✓ Successfully updated (3 files changed)

▶ Processing: python-tools
  ✓ Already up-to-date

════════════════════════════════════════════
                 SUMMARY
════════════════════════════════════════════

✓ Successful: 5
✗ Errors:     0
⊘ Skipped:    0

⏱  Duration: 0m 15s
⏰ Completed at: 2025-12-12 10:31:00

✓ All operations completed successfully!
```

## 🔧 How It Works

1. **Reads Configuration** - Loads the root folder path from `root_folder.txt`
2. **Validates Path** - Ensures the specified directory exists and is accessible
3. **Scans Directories** - Finds all subdirectories containing a `.git` folder
4. **Fetches Updates** - Runs `git fetch origin` to get the latest remote changes
5. **Checks for Updates** - Compares local and remote commit hashes
6. **Pulls Changes** - Runs `git pull` only if updates are available
7. **Reports Results** - Shows detailed statistics and execution summary

## 🎯 Use Cases

- **Daily Sync** - Keep all your projects up-to-date with a single command
- **Team Development** - Quickly sync multiple project repositories
- **CI/CD Preparation** - Update repositories before running builds
- **Project Management** - Maintain synchronized local copies of multiple repos
- **Learning & Exploration** - Keep example/tutorial repositories current

## 🔒 Security & Safety

- ✅ **Read-only by default** - Only pulls changes, never pushes
- ✅ **Dry-run option** - Preview changes before applying
- ✅ **Path validation** - Prevents accidents with invalid directories
- ✅ **Error isolation** - One failing repo doesn't affect others
- ✅ **No data loss** - Only updates, never deletes or modifies uncommitted work

## 🔧 Troubleshooting

### Common Issues

**Error: root_folder.txt not found!**
- Create the `root_folder.txt` file in the same directory as the script
- Ensure the filename is exactly `root_folder.txt` (case-sensitive on Unix)

**Error: Root folder does not exist!**
- Verify the path in `root_folder.txt` is correct
- Use absolute paths (not relative paths)
- Check for trailing spaces or invisible characters
- On Windows, ensure drive letter is correct (e.g., `D:\` not `d:\`)

**Failed to fetch from origin**
- Check your internet connection
- Verify Git credentials are configured
- Ensure the remote repository URL is valid
- Try manually: `cd <repo> && git fetch origin`

**Failed to pull changes**
- You may have uncommitted local changes
- Try stashing changes: `git stash` before running the script
- Check for merge conflicts in the repository

**Colors not showing on Windows**
- Use Windows 10 or later for ANSI color support
- Try running in Windows Terminal for better color support

## 🎨 Customization

### Modify Behavior

Edit the scripts to customize behavior:

**Skip Specific Repositories** (autopuller.sh):
```bash
# Add after line 105:
if [[ "$repo_name" == "skip-this-repo" ]]; then
    continue
fi
```

**Change Fetch Source** (both scripts):
- Replace `origin` with your preferred remote name
- Default: `git fetch origin` → Change to: `git fetch upstream`

## 📜 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 💡 Contributing

We welcome contributions! Here's how to get started:

1. **Fork** the repository on GitHub ([https://github.com/painteau/automatic-git-puller](https://github.com/painteau/automatic-git-puller))
2. **Create** a new branch (`git checkout -b feature/amazing-feature`)
3. **Make** your changes and test thoroughly
4. **Commit** your changes (`git commit -m 'Add amazing feature'`)
5. **Push** to your branch (`git push origin feature/amazing-feature`)
6. **Open** a Pull Request

### Contribution Guidelines

- Follow existing code style and conventions
- Test on both Windows and Unix systems if possible
- Update documentation for new features
- Add comments for complex logic
- Keep commits focused and descriptive

For major changes, please open an issue first to discuss your ideas.

## 🗺️ Roadmap

Future improvements we're considering:

- [ ] Parallel repository processing for faster execution
- [ ] Configuration file for per-repository settings
- [ ] Email/notification support for errors
- [ ] Log file generation
- [ ] Support for specific branch pulling
- [ ] Interactive mode for selective updates
- [ ] Git submodule support

## 📞 Support & Contact

- **Issues**: [GitHub Issues](https://github.com/painteau/automatic-git-puller/issues)
- **Email**: dev@gochu.fr
- **Maintainer**: [Painteau](https://github.com/painteau)

## 🙏 Acknowledgments

Thanks to all contributors and users who help make this tool better!

## 📈 Changelog

### Version 2.0 (2025-12-12)
- ✨ Added colored output for better readability
- ✨ Added dry-run mode (`--dry-run` / `-d`)
- ✨ Added verbose mode (`--verbose` / `-v`)
- ✨ Added statistics tracking (success/error/skip counts)
- ✨ Added execution time tracking
- ✨ Added smart update detection (only pull when needed)
- ✨ Added help command (`--help` / `-h`)
- ✨ Improved error handling and reporting
- ✨ Added branch awareness
- 🐛 Fixed path trimming issues
- 📚 Completely rebuilt documentation

### Version 1.0 (2024)
- 🎉 Initial release
- ✅ Basic repository scanning
- ✅ Git fetch and pull functionality
- ✅ Cross-platform support (Windows & Unix)

---

⭐ **If you find this tool useful, please consider giving it a star on GitHub!**

Maintained with ❤️ by [Painteau](https://github.com/painteau)
