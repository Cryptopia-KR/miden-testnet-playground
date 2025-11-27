#!/bin/bash
# Miden Salary Payment Demo Script
# Usage: ./scripts/demo-salary.sh

set -e

echo "========================================"
echo "  Miden Salary Payment Demo"
echo "  (PUBLIC vs PRIVATE Note Test)"
echo "========================================"

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

find_miden_cli() {
    if command -v miden-client &> /dev/null; then
        MIDEN_CLI="miden-client"
    elif [ -f "$HOME/miden-workspace/miden-client/target/release/miden-client" ]; then
        MIDEN_CLI="$HOME/miden-workspace/miden-client/target/release/miden-client"
    elif [ -f "$HOME/miden-workspace/miden-client/target/release/miden-client.exe" ]; then
        MIDEN_CLI="$HOME/miden-workspace/miden-client/target/release/miden-client.exe"
    else
        echo -e "${RED}Error: miden-client not found. Run setup.sh first.${NC}"
        exit 1
    fi
    echo -e "Using CLI: ${GREEN}$MIDEN_CLI${NC}\n"
}

measure_time() {
    local start=$(date +%s)
    "$@"
    local end=$(date +%s)
    local duration=$((end - start))
    echo -e "${BLUE}Time: ${duration}s${NC}\n"
}

create_accounts() {
    echo -e "${YELLOW}[Step 1] Creating accounts...${NC}\n"
    
    echo "Creating Boss wallet..."
    $MIDEN_CLI new-wallet --name "Boss"
    
    echo "Creating Employee1 wallet..."
    $MIDEN_CLI new-wallet --name "Employee1"
    
    echo "Creating Employee2 wallet..."
    $MIDEN_CLI new-wallet --name "Employee2"
    
    echo -e "${GREEN}Accounts created${NC}\n"
}

create_faucet() {
    echo -e "${YELLOW}[Step 2] Creating token faucet...${NC}\n"
    
    SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
    FAUCET_CONFIG="$SCRIPT_DIR/../configs/faucet-init.toml"
    
    if [ ! -f "$FAUCET_CONFIG" ]; then
        cat > "$FAUCET_CONFIG" << EOF
token_symbol = "DEMO"
decimals = 8
max_supply = 1000000000000000
EOF
    fi
    
    echo "Creating DEMO token faucet..."
    $MIDEN_CLI new-account faucet -i "$FAUCET_CONFIG"
    
    echo -e "${GREEN}Faucet created${NC}\n"
}

show_accounts() {
    echo -e "${YELLOW}Account list:${NC}\n"
    $MIDEN_CLI account
    echo ""
}

run_demo() {
    find_miden_cli
    
    echo "Choose an option:"
    echo "  1) Full demo (create new accounts + faucet)"
    echo "  2) Show existing accounts"
    echo ""
    read -p "Enter choice [1/2]: " choice
    
    case $choice in
        1)
            create_accounts
            create_faucet
            show_accounts
            echo -e "${GREEN}Demo setup complete!${NC}"
            echo "Next steps:"
            echo "  1. Copy the Faucet ID and Boss Account ID from above"
            echo "  2. Mint tokens: miden-client mint <faucet_id> <boss_id> 1000000000000"
            echo "  3. Send tokens: miden-client send <from> <to> <faucet> <amount> private"
            ;;
        2)
            show_accounts
            ;;
        *)
            echo "Invalid choice"
            exit 1
            ;;
    esac
}

run_demo
