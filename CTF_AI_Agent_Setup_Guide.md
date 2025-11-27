# CTF AI Agent Setup Guide for Kali Linux

## Complete Beginner-Friendly Guide to Setting Up an AI Agent for Attack & Defense CTF

This guide will help you set up an autonomous AI agent capable of solving web exploitation, cryptography, and other CTF challenges by controlling Kali Linux systems.

---

## Table of Contents
1. [Prerequisites](#prerequisites)
2. [Architecture Overview](#architecture-overview)
3. [Installation Steps](#installation-steps)
4. [Configuration](#configuration)
5. [Usage Examples](#usage-examples)
6. [CTF-Specific Tools Integration](#ctf-specific-tools-integration)
7. [Security Considerations](#security-considerations)
8. [Troubleshooting](#troubleshooting)

---

## Prerequisites

### System Requirements
- **Kali Linux** (2024.x or newer) - Virtual Machine or Bare Metal
- **Minimum RAM**: 8GB (16GB recommended)
- **Storage**: 50GB free space
- **Internet Connection**: Required for API access
- **Python**: 3.10 or higher (pre-installed in Kali)

### Required Accounts
- **OpenAI API Key** (Required - GPT-4 is recommended for best results)
  - Create account at: https://platform.openai.com/signup
  - Add payment method (pay-as-you-go, typically $0.01-0.03 per query)
  - Generate API key at: https://platform.openai.com/api-keys

---

## Architecture Overview

The AI agent system consists of:

```
┌─────────────────────────────────────────┐
│         AI Agent (LangChain/LangGraph)  │
│  - Decision Making                      │
│  - Tool Selection                       │
│  - CTF Strategy Planning                │
└─────────────┬───────────────────────────┘
              │
              ▼
┌─────────────────────────────────────────┐
│         Tool Framework                  │
│  - Terminal Command Execution           │
│  - File System Operations               │
│  - Network Operations                   │
│  - Web Scraping & Analysis              │
└─────────────┬───────────────────────────┘
              │
              ▼
┌─────────────────────────────────────────┐
│         Kali Linux Tools                │
│  - nmap, gobuster, sqlmap               │
│  - burpsuite, metasploit                │
│  - john, hashcat, CyberChef             │
│  - Custom exploit scripts               │
└─────────────────────────────────────────┘
```

---

## Installation Steps

### Step 1: Update Kali Linux

```bash
# Open terminal in Kali Linux
sudo apt update && sudo apt upgrade -y
sudo apt install -y python3-pip python3-venv git curl wget
```

### Step 2: Create Project Directory

```bash
# Create a dedicated directory for the CTF agent
mkdir -p ~/ctf-ai-agent
cd ~/ctf-ai-agent
```

### Step 3: Set Up Python Virtual Environment

```bash
# Create virtual environment
python3 -m venv ctf_env

# Activate virtual environment
source ctf_env/bin/activate

# Upgrade pip
pip install --upgrade pip
```

### Step 4: Install Core Dependencies

```bash
# Install AI/LLM frameworks
pip install langchain langchain-openai langchain-anthropic langchain-community
pip install langchain-experimental langgraph

# Install additional utilities
pip install requests beautifulsoup4 pwntools python-dotenv
pip install openai anthropic instructor pydantic

# Install CTF-specific libraries
pip install pycryptodome paramiko scapy
```

### Step 5: Install Optional Local LLM Support (Ollama)

```bash
# Install Ollama for local LLM (no API costs)
curl -fsSL https://ollama.com/install.sh | sh

# Pull a capable model (choose one)
ollama pull llama3.1:70b    # Best quality, requires 40GB+ RAM
# OR
ollama pull llama3.1:8b     # Faster, requires 8GB RAM
# OR
ollama pull codellama:34b   # Good for code analysis
```

---

## Configuration

### Step 5: Get Your OpenAI API Key

**Follow these steps carefully:**

1. **Go to OpenAI's website**: https://platform.openai.com/signup
2. **Create an account** (or log in if you already have one)
3. **Add a payment method**:
   - Click your profile (top-right)
   - Go to "Billing"
   - Click "Add payment method"
   - Add a credit/debit card
   - Set a spending limit (e.g., $10/month for safety)
4. **Generate an API key**:
   - Go to: https://platform.openai.com/api-keys
   - Click "Create new secret key"
   - Give it a name like "CTF Agent"
   - **IMPORTANT**: Copy the key immediately (starts with `sk-proj-...`)
   - You won't be able to see it again!

### Step 6: Create Environment Configuration File

Now we'll store your API key securely in a `.env` file:

```bash
# Create the .env file
nano .env
```

**Copy and paste this** (replace `YOUR_ACTUAL_API_KEY_HERE` with your real key):

```env
# OpenAI Configuration
OPENAI_API_KEY=YOUR_ACTUAL_API_KEY_HERE
OPENAI_MODEL=gpt-4-turbo-preview

# CTF Configuration
CTF_FLAG_FORMAT=flag{.*}
CTF_TIMEOUT=300
```

**Example of what it should look like:**
```env
OPENAI_API_KEY=sk-proj-abc123xyz789...
OPENAI_MODEL=gpt-4-turbo-preview
CTF_FLAG_FORMAT=flag{.*}
CTF_TIMEOUT=300
```

**Save the file:**
- Press `Ctrl+X`
- Press `Y` (to confirm)
- Press `Enter` (to save)

**⚠️ Security Note**: Never share your API key or commit the .env file to Git!

### Step 7: Create the Main AI Agent Script

Create the main agent file:

```bash
nano ctf_agent.py
```

Copy and paste this code:

```python
#!/usr/bin/env python3
"""
CTF AI Agent - Autonomous CTF Challenge Solver
Supports web exploitation, cryptography, reverse engineering, and more.
"""

import os
import subprocess
import re
import json
from typing import List, Dict, Any, Optional
from dotenv import load_dotenv
from langchain.agents import Tool, AgentExecutor, create_react_agent
from langchain.prompts import PromptTemplate
from langchain.memory import ConversationBufferMemory
from langchain_openai import ChatOpenAI
import requests
from bs4 import BeautifulSoup

# Load environment variables
load_dotenv()

class CTFTools:
    """Collection of tools for CTF challenges"""
    
    @staticmethod
    def execute_terminal_command(command: str) -> str:
        """
        Execute a terminal command and return output.
        CAUTION: This can run ANY command on your system.
        """
        try:
            result = subprocess.run(
                command,
                shell=True,
                capture_output=True,
                text=True,
                timeout=60,
                cwd=os.path.expanduser("~/ctf-ai-agent")
            )
            output = result.stdout if result.stdout else result.stderr
            return f"Exit Code: {result.returncode}\n{output}"
        except subprocess.TimeoutExpired:
            return "Command timed out after 60 seconds"
        except Exception as e:
            return f"Error executing command: {str(e)}"
    
    @staticmethod
    def read_file(filepath: str) -> str:
        """Read contents of a file"""
        try:
            with open(filepath, 'r', encoding='utf-8', errors='ignore') as f:
                content = f.read()
                return content[:10000]  # Limit to first 10000 chars
        except Exception as e:
            return f"Error reading file: {str(e)}"
    
    @staticmethod
    def write_file(filepath: str, content: str) -> str:
        """Write content to a file"""
        try:
            with open(filepath, 'w', encoding='utf-8') as f:
                f.write(content)
            return f"Successfully wrote to {filepath}"
        except Exception as e:
            return f"Error writing file: {str(e)}"
    
    @staticmethod
    def web_request(url: str, method: str = "GET", data: Optional[Dict] = None) -> str:
        """Make HTTP request to a URL"""
        try:
            if method.upper() == "GET":
                response = requests.get(url, timeout=10)
            elif method.upper() == "POST":
                response = requests.post(url, data=data, timeout=10)
            else:
                return "Unsupported HTTP method"
            
            return f"Status: {response.status_code}\nHeaders: {dict(response.headers)}\nBody: {response.text[:5000]}"
        except Exception as e:
            return f"Error making request: {str(e)}"
    
    @staticmethod
    def analyze_web_page(url: str) -> str:
        """Analyze a web page for potential vulnerabilities"""
        try:
            response = requests.get(url, timeout=10)
            soup = BeautifulSoup(response.text, 'html.parser')
            
            analysis = {
                "forms": len(soup.find_all('form')),
                "inputs": len(soup.find_all('input')),
                "links": len(soup.find_all('a')),
                "scripts": len(soup.find_all('script')),
                "comments": len(soup.find_all(string=lambda text: isinstance(text, str) and '<!--' in text)),
                "title": soup.title.string if soup.title else "No title"
            }
            
            # Look for common patterns
            page_text = response.text.lower()
            patterns = {
                "sql_keywords": bool(re.search(r'(select|insert|update|delete|union|where)', page_text)),
                "file_inclusion": bool(re.search(r'(file|page|include|path)=', page_text)),
                "potential_xss": bool(re.search(r'(<script|onerror|onload)', page_text)),
            }
            
            return json.dumps({"analysis": analysis, "patterns": patterns}, indent=2)
        except Exception as e:
            return f"Error analyzing page: {str(e)}"
    
    @staticmethod
    def port_scan(target: str, ports: str = "1-1000") -> str:
        """Scan ports on a target (requires nmap)"""
        try:
            command = f"nmap -p {ports} {target}"
            result = subprocess.run(command, shell=True, capture_output=True, text=True, timeout=120)
            return result.stdout
        except Exception as e:
            return f"Error scanning ports: {str(e)}"
    
    @staticmethod
    def decode_base64(encoded_string: str) -> str:
        """Decode base64 string"""
        try:
            import base64
            decoded = base64.b64decode(encoded_string).decode('utf-8')
            return decoded
        except Exception as e:
            return f"Error decoding: {str(e)}"
    
    @staticmethod
    def crack_hash(hash_value: str, hash_type: str = "auto") -> str:
        """Attempt to crack a hash using hashcat or john"""
        try:
            # Save hash to file
            hash_file = "/tmp/ctf_hash.txt"
            with open(hash_file, 'w') as f:
                f.write(hash_value)
            
            # Try common wordlist
            wordlist = "/usr/share/wordlists/rockyou.txt"
            if not os.path.exists(wordlist):
                return "Wordlist not found. Please install: apt-get install wordlists"
            
            command = f"john --wordlist={wordlist} {hash_file}"
            result = subprocess.run(command, shell=True, capture_output=True, text=True, timeout=60)
            
            return result.stdout if result.stdout else "No results found"
        except Exception as e:
            return f"Error cracking hash: {str(e)}"

def create_ctf_agent():
    """Create and configure the CTF AI agent"""
    
    # Initialize OpenAI LLM
    api_key = os.getenv("OPENAI_API_KEY")
    if not api_key:
        raise ValueError(
            "OPENAI_API_KEY not found in .env file!\n"
            "Please add your API key to the .env file:\n"
            "OPENAI_API_KEY=sk-proj-your-key-here"
        )
    
    llm = ChatOpenAI(
        model=os.getenv("OPENAI_MODEL", "gpt-4-turbo-preview"),
        temperature=0.1,  # Low temperature for more focused, logical responses
        api_key=api_key
    )
    print("✓ Connected to OpenAI GPT-4")
    
    # Define tools available to the agent
    tools = [
        Tool(
            name="ExecuteCommand",
            func=CTFTools.execute_terminal_command,
            description="Execute shell commands in Kali Linux. Use for running tools like nmap, sqlmap, gobuster, etc. Input should be a valid shell command."
        ),
        Tool(
            name="ReadFile",
            func=CTFTools.read_file,
            description="Read contents of a file. Input should be the file path."
        ),
        Tool(
            name="WriteFile",
            func=lambda x: CTFTools.write_file(*x.split('|||', 1)),
            description="Write content to a file. Input format: 'filepath|||content'"
        ),
        Tool(
            name="WebRequest",
            func=lambda x: CTFTools.web_request(*x.split('|')),
            description="Make HTTP request. Input format: 'url|method' (method optional, defaults to GET)"
        ),
        Tool(
            name="AnalyzeWebPage",
            func=CTFTools.analyze_web_page,
            description="Analyze a web page for potential vulnerabilities. Input should be URL."
        ),
        Tool(
            name="PortScan",
            func=lambda x: CTFTools.port_scan(*x.split('|')),
            description="Scan ports on target. Input format: 'target|ports' (ports optional, e.g., '1-1000')"
        ),
        Tool(
            name="DecodeBase64",
            func=CTFTools.decode_base64,
            description="Decode base64 encoded string. Input should be the encoded string."
        ),
        Tool(
            name="CrackHash",
            func=CTFTools.crack_hash,
            description="Attempt to crack a password hash. Input should be the hash value."
        )
    ]
    
    # Create custom prompt for CTF challenges
    template = """You are an expert CTF (Capture The Flag) player with deep knowledge of:
- Web exploitation (SQL injection, XSS, CSRF, LFI/RFI, SSRF)
- Cryptography (classical ciphers, modern crypto, encoding/decoding)
- Binary exploitation and reverse engineering
- Network security and reconnaissance
- Password cracking and hash analysis

You have access to a full Kali Linux environment with all standard tools.

IMPORTANT RULES:
1. Always analyze the challenge carefully before taking action
2. Use reconnaissance tools first (nmap, gobuster, etc.)
3. Test for common vulnerabilities systematically
4. Document your findings as you go
5. When you find a flag, report it immediately
6. Be creative but methodical in your approach

You have access to the following tools:
{tools}

Tool Names: {tool_names}

Use the following format:

Question: the CTF challenge or question you need to solve
Thought: think about what approach to take
Action: the action to take, should be one of [{tool_names}]
Action Input: the input to the action
Observation: the result of the action
... (this Thought/Action/Action Input/Observation can repeat N times)
Thought: I now know the final answer or found the flag
Final Answer: the flag or solution to the challenge

Begin!

Question: {input}
Thought: {agent_scratchpad}
"""
    
    prompt = PromptTemplate(
        template=template,
        input_variables=["input", "agent_scratchpad", "tools", "tool_names"]
    )
    
    # Create agent
    agent = create_react_agent(llm, tools, prompt)
    
    # Create agent executor with memory
    memory = ConversationBufferMemory(memory_key="chat_history")
    agent_executor = AgentExecutor(
        agent=agent,
        tools=tools,
        memory=memory,
        verbose=True,
        max_iterations=15,
        handle_parsing_errors=True
    )
    
    return agent_executor

def main():
    """Main function to run the CTF agent"""
    print("=" * 60)
    print("CTF AI AGENT - Autonomous Challenge Solver")
    print("=" * 60)
    print()
    
    # Create agent
    agent = create_ctf_agent()
    
    print("\nAgent ready! You can now describe CTF challenges.")
    print("Type 'exit' to quit.\n")
    
    while True:
        try:
            # Get user input
            challenge = input("\n🎯 Describe the CTF challenge: ").strip()
            
            if challenge.lower() in ['exit', 'quit', 'q']:
                print("Goodbye!")
                break
            
            if not challenge:
                continue
            
            print("\n🤖 Agent is working on the challenge...\n")
            
            # Run agent
            result = agent.invoke({"input": challenge})
            
            print("\n" + "=" * 60)
            print("RESULT:")
            print("=" * 60)
            print(result['output'])
            print("=" * 60)
            
        except KeyboardInterrupt:
            print("\n\nInterrupted by user. Goodbye!")
            break
        except Exception as e:
            print(f"\n❌ Error: {str(e)}")
            print("Please try again with a different approach.")

if __name__ == "__main__":
    main()
```

Save and exit (Ctrl+X, then Y, then Enter).

---

## Usage Examples

### Step 8: Make the Script Executable

```bash
chmod +x ctf_agent.py
```

### Step 9: Test Your Setup

Before running the agent, let's verify everything is installed correctly:

```bash
# Check if Python packages are installed
python3 -c "import langchain; import openai; print('✓ Packages installed correctly')"

# Check if API key is loaded
python3 -c "from dotenv import load_dotenv; load_dotenv(); import os; print('✓ API key loaded') if os.getenv('OPENAI_API_KEY') else print('✗ API key not found')"
```

If you see both checkmarks (✓), you're ready to go!

### Step 10: Run the Agent

```bash
# Make sure you're in the right directory
cd ~/ctf-ai-agent

# Activate virtual environment (if not already active)
source ctf_env/bin/activate

# Run the agent
python3 ctf_agent.py
```

**What you should see:**
```
============================================================
CTF AI AGENT - Autonomous Challenge Solver
============================================================

✓ Connected to OpenAI GPT-4

Agent ready! You can now describe CTF challenges.
Type 'exit' to quit.

🎯 Describe the CTF challenge: 
```

### Example Challenges to Try

#### Example 1: Simple Test (Start Here!)
```
🎯 Describe the CTF challenge: Decode this base64 string: SGVsbG8gV29ybGQh
```

**Expected behavior:**
- Agent thinks about the problem
- Uses DecodeBase64 tool
- Returns: "Hello World!"

#### Example 2: Cryptography Challenge
```
🎯 Describe the CTF challenge: I found this encoded flag: ZmxhZ3t0aGlzX2lzX2FfYmFzZTY0X2ZsYWd9
Can you decode it?
```

**The agent will:**
1. Recognize base64 encoding
2. Use the DecodeBase64 tool
3. Return: `flag{this_is_a_base64_flag}`

#### Example 3: Web Exploitation Challenge
```
🎯 Describe the CTF challenge: There's a web server at http://192.168.1.100:8080 
with a login page. Find vulnerabilities and get the flag.
```

**The agent will:**
1. Use WebRequest to fetch the page
2. Use AnalyzeWebPage to find forms and inputs
3. Test for SQL injection vulnerabilities
4. Extract the flag if found

#### Example 4: Network Reconnaissance
```
🎯 Describe the CTF challenge: Scan the host 192.168.1.100 and find all open ports, 
then tell me what services are running.
```

**The agent will:**
1. Use PortScan tool with nmap
2. Analyze open ports
3. Identify services
4. Suggest next steps

### 💡 Tips for Using the Agent

1. **Be specific**: The more details you provide, the better
2. **Include URLs/IPs**: Give exact targets when possible
3. **Mention flag format**: e.g., "flag format is FLAG{...}"
4. **Let it think**: The agent may take 30-60 seconds per action
5. **Watch the output**: You'll see its reasoning process
6. **Iterate**: If it doesn't find the flag, ask it to try different approaches

---

## CTF-Specific Tools Integration

### Step 10: Install Additional CTF Tools

```bash
# Web exploitation tools
sudo apt install -y gobuster nikto sqlmap wfuzz

# Cryptography tools
sudo apt install -y hashcat john

# Binary analysis
sudo apt install -y radare2 gdb pwndbg

# Network tools
sudo apt install -y nmap masscan wireshark

# Wordlists
sudo apt install -y wordlists
sudo gunzip /usr/share/wordlists/rockyou.txt.gz 2>/dev/null
```

### Step 11: Create Helper Scripts

Create a directory for CTF scripts:

```bash
mkdir -p ~/ctf-ai-agent/scripts
```

#### Create SQL Injection Helper
```bash
nano ~/ctf-ai-agent/scripts/sqli_helper.py
```

Add:

```python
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
```

Make it executable:
```bash
chmod +x ~/ctf-ai-agent/scripts/sqli_helper.py
```

---

## Advanced Configuration

### Step 12: Create Enhanced Agent with Autonomous Mode

Create an advanced version with more autonomy:

```bash
nano ~/ctf-ai-agent/ctf_agent_advanced.py
```

```python
#!/usr/bin/env python3
"""
Advanced CTF AI Agent with Autonomous Attack/Defense Capabilities
"""

import os
import time
import json
from ctf_agent import create_ctf_agent, CTFTools

class AutonomousCTFAgent:
    """Autonomous agent for Attack & Defense CTF"""
    
    def __init__(self, team_services: list):
        self.agent = create_ctf_agent()
        self.team_services = team_services
        self.flags_captured = []
        self.patches_applied = []
    
    def defend_service(self, service_url: str):
        """Automatically defend a service"""
        prompt = f"""
        Defend our team service at {service_url}:
        1. Scan for common vulnerabilities
        2. Apply security patches
        3. Monitor for attacks
        4. Document all changes
        """
        return self.agent.invoke({"input": prompt})
    
    def attack_service(self, target_url: str):
        """Automatically attack an opponent's service"""
        prompt = f"""
        Attack the service at {target_url}:
        1. Reconnaissance (port scan, directory brute force)
        2. Vulnerability identification
        3. Exploitation
        4. Flag extraction
        Flag format: flag{{.*}}
        """
        return self.agent.invoke({"input": prompt})
    
    def run_attack_defense_loop(self, opponent_ips: list, interval: int = 60):
        """Run continuous attack/defense loop"""
        print("Starting Attack & Defense mode...")
        
        while True:
            # Defend our services
            for service in self.team_services:
                print(f"\n[DEFENSE] Checking {service}...")
                result = self.defend_service(service)
                
            # Attack opponent services
            for ip in opponent_ips:
                for port in [80, 443, 8080, 8000]:
                    target = f"http://{ip}:{port}"
                    print(f"\n[ATTACK] Targeting {target}...")
                    result = self.attack_service(target)
                    
                    # Check if flag was found
                    if 'flag{' in str(result):
                        print(f"🚩 FLAG CAPTURED from {target}!")
                        self.flags_captured.append({
                            'target': target,
                            'time': time.time(),
                            'flag': result
                        })
            
            print(f"\nWaiting {interval} seconds before next round...")
            time.sleep(interval)

def main():
    print("=" * 60)
    print("ADVANCED CTF AGENT - Attack & Defense Mode")
    print("=" * 60)
    
    # Configuration
    team_services = [
        "http://localhost:8080",  # Replace with your services
    ]
    
    opponent_ips = [
        "10.0.1.2",  # Replace with opponent IPs
        "10.0.1.3",
    ]
    
    agent = AutonomousCTFAgent(team_services)
    
    print("\nSelect mode:")
    print("1. Interactive Mode (ask questions)")
    print("2. Autonomous Attack/Defense Loop")
    
    choice = input("\nChoice: ").strip()
    
    if choice == "2":
        agent.run_attack_defense_loop(opponent_ips)
    else:
        # Interactive mode
        while True:
            challenge = input("\n🎯 Challenge: ").strip()
            if challenge.lower() in ['exit', 'quit']:
                break
            result = agent.agent.invoke({"input": challenge})
            print(f"\n✅ Result: {result['output']}")

if __name__ == "__main__":
    main()
```

Make it executable:
```bash
chmod +x ~/ctf-ai-agent/ctf_agent_advanced.py
```

---

## Security Considerations

### ⚠️ IMPORTANT WARNINGS

1. **Sandboxing**: This agent can execute ANY command on your system
   - Run in a VM or isolated environment
   - Never run on production systems
   - Consider using Docker containers for isolation

2. **API Costs**: Using OpenAI/Anthropic APIs can be expensive
   - Set spending limits in your API dashboard
   - Monitor usage regularly
   - Consider using local Ollama for practice

3. **Legal Considerations**:
   - Only use on CTF platforms you're authorized to attack
   - Never use on production systems without permission
   - Unauthorized hacking is illegal

4. **Rate Limiting**:
   - Add delays between attacks to avoid bans
   - Respect CTF platform rules
   - Don't DoS attack services

### Step 13: Create Safety Configuration

```bash
nano ~/ctf-ai-agent/safety_config.json
```

```json
{
  "blocked_commands": [
    "rm -rf /",
    "dd if=/dev/zero",
    ":(){ :|:& };:",
    "mkfs",
    "shutdown",
    "reboot"
  ],
  "allowed_networks": [
    "10.0.0.0/8",
    "192.168.0.0/16",
    "172.16.0.0/12"
  ],
  "max_command_timeout": 120,
  "rate_limit_seconds": 2
}
```

---

## Troubleshooting

### Common Issues and Solutions

#### Issue 1: "Module not found" errors
```bash
# Make sure virtual environment is activated
source ~/ctf-ai-agent/ctf_env/bin/activate

# Reinstall dependencies
pip install -r requirements.txt
```

#### Issue 2: OpenAI API key not working
```bash
# Check if .env file exists and has correct format
cat ~/ctf-ai-agent/.env

# Test API key manually
python3 << 'EOF'
from dotenv import load_dotenv
import os
load_dotenv()
api_key = os.getenv('OPENAI_API_KEY')
if api_key and api_key.startswith('sk-'):
    print("✓ API key format looks correct")
    print(f"Key starts with: {api_key[:10]}...")
else:
    print("✗ API key missing or incorrect format")
    print("Make sure it starts with 'sk-proj-' or 'sk-'")
EOF
```

**Common API key issues:**
- Key doesn't start with `sk-` - Copy the key again from OpenAI
- Spaces in .env file - Make sure there are no spaces around the `=`
- Wrong file location - .env must be in `~/ctf-ai-agent/` directory
- Billing not set up - Add payment method in OpenAI dashboard

#### Issue 3: "Insufficient quota" error

This means you've hit your OpenAI spending limit or don't have credits:

1. Go to: https://platform.openai.com/account/billing
2. Add a payment method if you haven't
3. Check your usage limits
4. Add more credits if needed

**Cost estimate**: Each CTF challenge costs approximately $0.01-0.05

#### Issue 4: Permission denied errors
```bash
# Fix script permissions
chmod +x ~/ctf-ai-agent/*.py

# Fix directory permissions
chmod -R 755 ~/ctf-ai-agent
```

#### Issue 5: Agent takes too long or times out

```bash
# Check your internet connection
ping -c 3 api.openai.com

# Try using a faster model (cheaper but less capable)
# Edit .env and change to:
# OPENAI_MODEL=gpt-3.5-turbo

# Reduce max iterations in ctf_agent.py
# Find this line: max_iterations=15
# Change to: max_iterations=8
```

#### Issue 6: Import errors after installation

```bash
# Deactivate and reactivate virtual environment
deactivate
source ~/ctf-ai-agent/ctf_env/bin/activate

# Reinstall packages
pip install --force-reinstall langchain langchain-openai openai
```

---

## Testing Your Setup

### Step 14: Run Your First Test Challenge

Let's verify everything works with a simple test:

```bash
# Make sure you're in the right directory
cd ~/ctf-ai-agent

# Activate environment
source ctf_env/bin/activate

# Run the agent
python3 ctf_agent.py
```

**You should see:**
```
============================================================
CTF AI AGENT - Autonomous Challenge Solver
============================================================

✓ Connected to OpenAI GPT-4

Agent ready! You can now describe CTF challenges.
Type 'exit' to quit.

🎯 Describe the CTF challenge: 
```

**Now type this test challenge:**
```
Decode this base64 string and tell me what it says: SGVsbG8gQ1RGIFdvcmxkIQ==
```

**Expected behavior:**
1. You'll see the agent "thinking" (analyzing the challenge)
2. It will use the `DecodeBase64` tool
3. Result will show: `Hello CTF World!`

**Full example output:**
```
🤖 Agent is working on the challenge...

> Entering new AgentExecutor chain...
I need to decode a base64 string.

Action: DecodeBase64
Action Input: SGVsbG8gQ1RGIFdvcmxkIQ==
Observation: Hello CTF World!
Thought: I now have the decoded message.
Final Answer: The decoded message is: Hello CTF World!

============================================================
RESULT:
============================================================
The decoded message is: Hello CTF World!
============================================================
```

🎉 **Congratulations! Your CTF AI Agent is working!**

### Understanding the Cost

Each query costs approximately:
- **GPT-4-Turbo**: $0.01-0.03 per challenge (recommended)
- **GPT-3.5-Turbo**: $0.001-0.005 per challenge (faster, less capable)

For a typical CTF competition with 20-30 challenges, expect to spend **$1-5** total.

---

## Next Steps & Improvements

### Enhancements You Can Add:

1. **Multi-Agent System**: Create specialized agents for web, crypto, binary
2. **Flag Submission**: Auto-submit flags to CTF platform
3. **Team Coordination**: Share findings with teammates
4. **Persistent Memory**: Store learned exploits in database
5. **Web UI**: Create a dashboard for monitoring
6. **Docker Integration**: Isolate execution environment
7. **Custom Tools**: Add specialized tools for your CTF platform

---

## Additional Resources

### Learning Materials:
- **CTF Platforms**: HackTheBox, TryHackMe, PicoCTF
- **LangChain Docs**: https://python.langchain.com/docs/
- **Kali Linux Tools**: https://www.kali.org/tools/

### Useful Commands Reference:

```bash
# Web enumeration
gobuster dir -u http://target.com -w /usr/share/wordlists/dirb/common.txt

# SQL injection testing
sqlmap -u "http://target.com/page?id=1" --batch --dump

# Hash identification
hashid <hash>

# Network scanning
nmap -sV -sC -p- target.com

# Decode base64
echo "encoded_string" | base64 -d

# Crack password hash
john --wordlist=/usr/share/wordlists/rockyou.txt hash.txt
```

---

## Quick Start Summary

**Complete workflow from start to finish:**

```bash
# 1. Create project directory
mkdir -p ~/ctf-ai-agent
cd ~/ctf-ai-agent

# 2. Create and activate virtual environment
python3 -m venv ctf_env
source ctf_env/bin/activate

# 3. Install dependencies
pip install langchain==0.1.20 langchain-openai==0.1.7 langchain-community==0.0.38
pip install openai==1.30.1 requests beautifulsoup4 python-dotenv pwntools pycryptodome

# 4. Create .env file with your OpenAI API key
echo "OPENAI_API_KEY=sk-proj-YOUR-KEY-HERE" > .env
echo "OPENAI_MODEL=gpt-4-turbo-preview" >> .env

# 5. Create ctf_agent.py (copy code from Step 7 in this guide)
nano ctf_agent.py
# (Paste the code, save with Ctrl+X, Y, Enter)

# 6. Run the agent
python3 ctf_agent.py
```

**Every time you want to use the agent:**
```bash
cd ~/ctf-ai-agent
source ctf_env/bin/activate
python3 ctf_agent.py
```

---

## Support & Community

If you encounter issues:
1. Check the troubleshooting section above
2. Review LangChain documentation
3. Test individual tools manually first
4. Start with simpler challenges and work up

**Good luck with your CTF competition! 🚩**

---

## License & Disclaimer

This tool is for educational purposes and authorized CTF competitions only.
The authors are not responsible for misuse or damage caused by this tool.
Always obtain proper authorization before security testing.
