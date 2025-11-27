#!/bin/bash
# Quick Setup Script for CTF AI Agent on Kali Linux

set -e  # Exit on error

echo "=========================================="
echo "CTF AI Agent - Quick Setup Script"
echo "=========================================="
echo ""

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Check if running on Linux
if [[ "$OSTYPE" != "linux-gnu"* ]]; then
    echo -e "${RED}This script is designed for Kali Linux${NC}"
    echo "Please run manually on other systems"
    exit 1
fi

# Step 1: Update system
echo -e "${YELLOW}[1/8] Updating system packages...${NC}"
sudo apt update
sudo apt upgrade -y
sudo apt install -y python3-pip python3-venv git curl wget

# Step 2: Create project directory
echo -e "${YELLOW}[2/8] Creating project directory...${NC}"
mkdir -p ~/ctf-ai-agent
cd ~/ctf-ai-agent

# Step 3: Create virtual environment
echo -e "${YELLOW}[3/8] Setting up Python virtual environment...${NC}"
python3 -m venv ctf_env
source ctf_env/bin/activate
pip install --upgrade pip

# Step 4: Install Python dependencies
echo -e "${YELLOW}[4/8] Installing Python dependencies...${NC}"
pip install langchain langchain-openai langchain-anthropic langchain-community
pip install langchain-experimental langgraph
pip install requests beautifulsoup4 pwntools python-dotenv
pip install openai anthropic instructor pydantic

# Step 5: Install CTF tools
echo -e "${YELLOW}[5/8] Installing CTF tools...${NC}"
sudo apt install -y gobuster nikto sqlmap wfuzz hashcat john radare2 gdb nmap masscan wireshark wordlists

# Uncompress rockyou wordlist
sudo gunzip /usr/share/wordlists/rockyou.txt.gz 2>/dev/null || echo "rockyou.txt already extracted"

# Step 6: Create .env template
echo -e "${YELLOW}[6/8] Creating environment configuration template...${NC}"
cat > .env << 'EOF'
# OpenAI Configuration (Recommended)
# Get your API key from: https://platform.openai.com/api-keys
OPENAI_API_KEY=your-key-here
OPENAI_MODEL=gpt-4-turbo-preview

# OR Anthropic Configuration
# Get your API key from: https://console.anthropic.com/
# ANTHROPIC_API_KEY=your-key-here
# ANTHROPIC_MODEL=claude-3-5-sonnet-20241022

# OR Local Ollama (No API key needed)
# OLLAMA_BASE_URL=http://localhost:11434
# OLLAMA_MODEL=llama3.1:70b

# CTF Configuration
CTF_FLAG_FORMAT=flag{.*}
CTF_TIMEOUT=300
EOF

# Step 7: Offer to install Ollama
echo -e "${YELLOW}[7/8] Do you want to install Ollama for local LLM? (y/n)${NC}"
read -p "Choice: " install_ollama

if [[ "$install_ollama" == "y" || "$install_ollama" == "Y" ]]; then
    echo "Installing Ollama..."
    curl -fsSL https://ollama.com/install.sh | sh
    
    echo -e "${YELLOW}Which model do you want to download?${NC}"
    echo "1. llama3.1:8b (Fast, 8GB RAM)"
    echo "2. llama3.1:70b (Best quality, 40GB+ RAM)"
    echo "3. codellama:34b (Good for code, 20GB RAM)"
    echo "4. Skip for now"
    read -p "Choice: " model_choice
    
    case $model_choice in
        1) ollama pull llama3.1:8b ;;
        2) ollama pull llama3.1:70b ;;
        3) ollama pull codellama:34b ;;
        *) echo "Skipping model download" ;;
    esac
fi

# Step 8: Create helper scripts directory
echo -e "${YELLOW}[8/8] Creating helper scripts...${NC}"
mkdir -p scripts

# Create SQL injection helper
cat > scripts/sqli_helper.py << 'EOF'
#!/usr/bin/env python3
import requests
import sys

def test_sql_injection(url, param):
    """Test for SQL injection"""
    payloads = [
        "' OR '1'='1",
        "' OR '1'='1' --",
        "' OR '1'='1' /*",
        "admin' --",
        "' UNION SELECT NULL--"
    ]
    
    for payload in payloads:
        test_url = f"{url}?{param}={payload}"
        try:
            response = requests.get(test_url, timeout=5)
            if "error" in response.text.lower() or len(response.text) > 1000:
                print(f"[+] Potential SQLi with: {payload}")
                print(f"    Response length: {len(response.text)}")
        except Exception as e:
            print(f"[-] Error: {e}")

if __name__ == "__main__":
    if len(sys.argv) < 3:
        print("Usage: python3 sqli_helper.py <url> <param>")
        sys.exit(1)
    
    test_sql_injection(sys.argv[1], sys.argv[2])
EOF

chmod +x scripts/sqli_helper.py

# Create activation script
cat > activate.sh << 'EOF'
#!/bin/bash
# Quick activation script
source ~/ctf-ai-agent/ctf_env/bin/activate
cd ~/ctf-ai-agent
echo "CTF AI Agent environment activated!"
echo "Run: python3 ctf_agent.py"
EOF

chmod +x activate.sh

# Final instructions
echo ""
echo -e "${GREEN}=========================================="
echo "Setup Complete!"
echo "==========================================${NC}"
echo ""
echo -e "${GREEN}Next steps:${NC}"
echo "1. Edit .env file and add your API key:"
echo "   nano ~/ctf-ai-agent/.env"
echo ""
echo "2. Copy the main agent scripts from the documentation"
echo ""
echo "3. Activate the environment and run:"
echo "   source ~/ctf-ai-agent/ctf_env/bin/activate"
echo "   python3 ctf_agent.py"
echo ""
echo -e "${YELLOW}Note: You need to create ctf_agent.py from the documentation${NC}"
echo ""
echo "Documentation is in: ~/ctf-ai-agent/CTF_AI_Agent_Setup_Guide.md"
echo ""
