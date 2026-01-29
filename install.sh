#!/bin/bash
set -e

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
MAGENTA='\033[0;35m'
NC='\033[0m' # No Color

echo -e "${MAGENTA}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${MAGENTA}  Browser Supply Installer${NC}"
echo -e "${MAGENTA}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "🍎 Ah, the fruit tree company!"
echo ""

# Detect OS
detect_os() {
    if [[ "$OSTYPE" == "darwin"* ]]; then
        echo "macos"
    elif [[ "$OSTYPE" == "linux-gnu"* ]]; then
        echo "linux"
    else
        echo "unknown"
    fi
}

OS=$(detect_os)
echo -e "🖥  Detected: ${GREEN}$OS${NC}"

# Check if running in non-interactive mode (piped to bash)
if [ ! -t 0 ]; then
    # stdin is not a terminal - we're being piped
    echo ""
    echo -e "${YELLOW}Warning:${NC} Running in non-interactive mode because stdin is not a TTY."
    echo ""

    # Check if we have sudo access already cached
    if ! sudo -n true 2>/dev/null; then
        echo -e "${RED}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
        echo -e "${RED}  Sudo access required!${NC}"
        echo -e "${RED}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
        echo ""
        echo -e "The installer needs sudo access but can't prompt for your password"
        echo -e "when running via ${YELLOW}curl | bash${NC}."
        echo ""
        echo -e "Please run one of these commands instead:"
        echo ""
        echo -e "  ${GREEN}Option 1:${NC} Pre-authenticate sudo, then run the installer:"
        echo -e "    ${YELLOW}sudo -v && curl -fsSL https://molt.bot/install.sh | bash${NC}"
        echo ""
        echo -e "  ${GREEN}Option 2:${NC} Download and run the script directly:"
        echo -e "    ${YELLOW}curl -fsSL https://molt.bot/install.sh -o install.sh${NC}"
        echo -e "    ${YELLOW}bash install.sh${NC}"
        echo ""
        exit 1
    fi
    echo -e "${GREEN}✓${NC} Sudo access is available (cached credentials)"
fi

# Install Homebrew if not present (macOS/Linux)
install_homebrew() {
    if command -v brew &> /dev/null; then
        echo -e "${GREEN}✓${NC} Homebrew is already installed"
        return 0
    fi

    echo -e "→ Installing Homebrew..."

    # For non-interactive mode, we need to set NONINTERACTIVE
    if [ ! -t 0 ]; then
        export NONINTERACTIVE=1
    fi

    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"

    # Add Homebrew to PATH for the current session
    if [[ "$OS" == "macos" ]]; then
        if [[ -f /opt/homebrew/bin/brew ]]; then
            eval "$(/opt/homebrew/bin/brew shellenv)"
        elif [[ -f /usr/local/bin/brew ]]; then
            eval "$(/usr/local/bin/brew shellenv)"
        fi
    elif [[ "$OS" == "linux" ]]; then
        if [[ -f /home/linuxbrew/.linuxbrew/bin/brew ]]; then
            eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv)"
        fi
    fi

    echo -e "${GREEN}✓${NC} Homebrew installed successfully"
}

# Main installation
main() {
    if [[ "$OS" == "unknown" ]]; then
        echo -e "${RED}Error:${NC} Unsupported operating system: $OSTYPE"
        exit 1
    fi

    install_homebrew

    # Add your additional installation steps here
    # For example:
    # echo -e "→ Installing Browser Supply..."
    # brew install browsersupply

    echo ""
    echo -e "${GREEN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${GREEN}  Installation complete!${NC}"
    echo -e "${GREEN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
}

main "$@"
