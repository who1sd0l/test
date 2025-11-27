# CTF AI Agent - Attack & Defense Edition

An autonomous AI agent for solving CTF (Capture The Flag) challenges in Kali Linux. This agent can perform web exploitation, cryptography, network reconnaissance, and more.

## 🚀 Quick Start (5 Minutes)

### Prerequisites:
1. **Get OpenAI API Key**: https://platform.openai.com/api-keys
2. **Have Kali Linux** (VM or bare metal)

### Setup Steps:

```bash
# 1. Create project directory
mkdir -p ~/ctf-ai-agent
cd ~/ctf-ai-agent

# 2. Set up Python virtual environment
python3 -m venv ctf_env
source ctf_env/bin/activate

# 3. Install dependencies
pip install langchain==0.1.20 langchain-openai==0.1.7 openai==1.30.1
pip install requests beautifulsoup4 python-dotenv pwntools

# 4. Create .env file with your OpenAI API key
echo "OPENAI_API_KEY=sk-proj-YOUR-KEY-HERE" > .env
echo "OPENAI_MODEL=gpt-4-turbo-preview" >> .env

# 5. Create ctf_agent.py (copy from CTF_AI_Agent_Setup_Guide.md)
nano ctf_agent.py
# Paste the code from the guide, save and exit

# 6. Run the agent!
python3 ctf_agent.py
```

**🎯 Test with this challenge:**
```
Decode this base64: SGVsbG8gQ1RGIFdvcmxkIQ==
```

Expected result: `Hello CTF World!`

## 📚 Documentation

See **CTF_AI_Agent_Setup_Guide.md** for:
- Complete step-by-step installation guide
- Detailed usage examples
- Security considerations
- Troubleshooting tips
- Advanced configurations

## ⚡ Features

- **Web Exploitation**: SQL injection, XSS, LFI/RFI, SSRF detection
- **Cryptography**: Encoding/decoding, hash cracking, cipher analysis
- **Network Recon**: Port scanning, service enumeration
- **Autonomous Mode**: Continuous attack/defense loops
- **Full Kali Integration**: Access to all Kali Linux tools
- **Powered by OpenAI GPT-4**: Industry-leading AI for complex problem solving

## 🔧 System Requirements

- **OS**: Kali Linux 2024.x or newer
- **RAM**: 8GB minimum (16GB recommended)
- **Storage**: 50GB free space
- **Python**: 3.10+
- **OpenAI API Key**: Required (get from https://platform.openai.com)
- **Cost**: ~$0.01-0.05 per CTF challenge (~$1-5 for full competition)

## 🎯 Example Use Cases

### Web Challenge
```
Challenge: "Find vulnerabilities in http://target.com/login and get the flag"
```

### Crypto Challenge
```
Challenge: "Decode: ZmxhZ3t0ZXN0fQ=="
```

### Network Challenge
```
Challenge: "Scan 192.168.1.0/24 and find open web services"
```

## ⚠️ Security & Legal

- **Only use in authorized CTF competitions**
- **Run in isolated VM environment**
- **Never use on production systems without permission**
- **Unauthorized access is illegal**

## 📦 What's Included

```
A&D/
├── CTF_AI_Agent_Setup_Guide.md  # Complete documentation
├── requirements.txt              # Python dependencies
├── quick_setup.sh               # Automated setup script
└── README.md                    # This file
```

## 💰 Cost Information

- **OpenAI API**: Pay-as-you-go pricing
- **GPT-4-Turbo**: ~$0.01-0.03 per challenge (recommended)
- **Typical CTF competition**: $1-5 total
- **Set spending limits** in your OpenAI dashboard for safety

## 🛠️ Complete Setup Instructions

See **CTF_AI_Agent_Setup_Guide.md** for:
- Step-by-step OpenAI account setup
- Detailed installation instructions
- Complete Python code for the agent
- Testing and troubleshooting guides
- Real CTF challenge examples

## 🎓 Learning Resources

- **CTF Platforms**: HackTheBox, TryHackMe, PicoCTF
- **LangChain Docs**: https://python.langchain.com/docs/
- **Kali Tools**: https://www.kali.org/tools/

## 🤝 Contributing

This is an educational project. Feel free to:
- Add new CTF-specific tools
- Improve the agent's reasoning
- Create specialized sub-agents
- Add support for more challenge types

## 📝 License

Educational use only. See documentation for full disclaimer.

## 🆘 Support

Having issues?
1. Check the troubleshooting section in the documentation
2. Verify your API keys are configured correctly
3. Ensure all dependencies are installed
4. Test with simple challenges first

---

**Happy Hacking! 🚩**

*Remember: With great power comes great responsibility. Only hack what you're authorized to hack.*
