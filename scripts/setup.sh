#!/bin/bash
# Miden Testnet Environment Setup Script
# Usage: ./scripts/setup.sh

set -e

echo "========================================"
echo "  Miden Testnet Environment Setup"
echo "========================================"

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

check_requirements() {
    echo -e "\n${YELLOW}[1/5] Checking requirements...${NC}"
    
    if ! command -v rustc &> /dev/null; then
        echo -e "${RED}Error: Rust is not installed${NC}"
        echo "Install Rust: https://rustup.rs/"
        exit 1
    fi
    
    RUST_VERSION=$(rustc --version | awk '{print $2}')
    echo -e "  Rust version: ${GREEN}$RUST_VERSION${NC}"
    
    if ! command -v git &> /dev/null; then
        echo -e "${RED}Error: Git is not installed${NC}"
        exit 1
    fi
    echo -e "  Git: ${GREEN}OK${NC}"
}

setup_miden_client() {
    echo -e "\n${YELLOW}[2/5] Setting up miden-client...${NC}"
    
    MIDEN_DIR="$HOME/miden-workspace"
    mkdir -p "$MIDEN_DIR"
    cd "$MIDEN_DIR"
    
    if [ -d "miden-client" ]; then
        echo "  miden-client already exists, updating..."
        cd miden-client
        git fetch origin
        git checkout next
        git pull origin next
    else
        echo "  Cloning miden-client..."
        git clone https://github.com/0xPolygonMiden/miden-client.git
        cd miden-client
        git checkout next
    fi
    
    echo -e "\n${YELLOW}[3/5] Building miden-client CLI (this may take a few minutes)...${NC}"
    cargo build --release -p miden-client-cli
    
    if [ -f "target/release/miden-client" ]; then
        MIDEN_CLI="$MIDEN_DIR/miden-client/target/release/miden-client"
    elif [ -f "target/release/miden-client.exe" ]; then
        MIDEN_CLI="$MIDEN_DIR/miden-client/target/release/miden-client.exe"
    else
        echo -e "${RED}Error: Build failed${NC}"
        exit 1
    fi
    
    echo -e "  CLI built at: ${GREEN}$MIDEN_CLI${NC}"
}

init_miden() {
    echo -e "\n${YELLOW}[4/5] Initializing Miden client...${NC}"
    
    if [ -d "$HOME/.miden" ]; then
        echo "  Backing up existing .miden folder..."
        mv "$HOME/.miden" "$HOME/.miden.backup.$(date +%Y%m%d%H%M%S)"
    fi
    
    "$MIDEN_CLI" init --rpc-url https://rpc.testnet.miden.io
    
    echo -e "  Miden initialized with testnet: ${GREEN}OK${NC}"
}

finish() {
    echo -e "\n${YELLOW}[5/5] Setup complete!${NC}"
    echo ""
    echo "========================================"
    echo -e "${GREEN}  Miden Testnet Ready!${NC}"
    echo "========================================"
    echo ""
    echo "Miden CLI location:"
    echo "  $MIDEN_CLI"
    echo ""
    echo "Quick start commands:"
    echo "  miden-client account                    # List accounts"
    echo "  miden-client new-wallet --name MyWallet # Create wallet"
    echo "  miden-client sync                       # Sync with testnet"
    echo ""
}

main() {
    check_requirements
    setup_miden_client
    init_miden
    finish
}

main
