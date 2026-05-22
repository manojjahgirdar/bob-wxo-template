# watsonx Orchestrate Agent Development Template

Template for watsonx Orchestrate agent development using the ADK (Agent Development Kit).

## Overview

This template provides a structured workspace for developing AI agents with watsonx Orchestrate. It includes:

- **Agents** – Agent YAML definitions and configurations
- **Tools** – Custom Python tools and plugins
- **Toolkits** – MCP (Model Context Protocol) toolkit implementations
- **Connections** – Connection configurations for external services
- **Knowledge Bases** – Knowledge base definitions for RAG capabilities
- **Models** – External model configurations

## Prerequisites

- **Python 3.12 or greater** (required for watsonx Orchestrate ADK)
- **watsonx Orchestrate account** with API credentials
- **Git** (for version control)
- **BOB** (recommended — setup runs automatically on open)

---

## Quick Setup

### Open the repo in VS Code — that's it.

```bash
git clone <your-repo-url>
code <repo-name>
```

When VS Code opens the workspace, it will **automatically run the setup script**
in a terminal panel. You'll see it appear at the bottom of the screen.

> **First time only:** VS Code may show a prompt —
> *"This workspace has tasks configured to run automatically. Allow?"*
> Click **Allow** (or **Always allow for this workspace**) and setup will proceed.

The script will:

| Step | What it does |
|------|-------------|
| Check Python version | Exits with a clear message if Python 3.12+ is not found |
| Install `requirements.txt` | Installs into system Python path so MCP stdio tools work correctly |
| Create virtual environment | Creates `orchestrate_venv/` in the project root |
| Install ADK | Installs `ibm-watsonx-orchestrate` inside the virtual environment |

Once the terminal shows **"Environment setup complete! 🎉"**, you're ready.

---

### After setup: activate the virtual environment

```bash
source orchestrate_venv/bin/activate
```

> You'll need to run this each time you open a new terminal.

### Configure your Orchestrate environment

**Option A – You already have an environment configured:**

```bash
orchestrate env activate <name>
```

**Option B – First time (create a new environment):**

```bash
orchestrate env add --name <name> --url <service_instance_url>
orchestrate env activate <name>
```

You'll need:
- **API Key** – Your watsonx Orchestrate API key
- **service_instance_url** – Your watsonx Orchestrate instance URL

---

## Project Structure

```
.
├── setup_orchestrate_env.sh
├── requirements.txt
├── workspace_config.yaml
├── AGENTS.md               # ← Agent development guidelines
├── best_practices.md       # ← Best practices for watsonx Orchestrate
│
├── agents/                 # ← Agent YAML definitions
├── tools/                  # ← Custom Python tools
│   └── plugins/            # ← Tool plugins (guardrails, email masking, etc.)
├── toolkits/               # ← MCP toolkit implementations
├── connections/            # ← Connection configurations
├── knowledge-bases/        # ← Knowledge base YAML definitions
├── models/                 # ← External model configurations
└── evaluations/            # ← Agent evaluation configurations
```

---

## Common Commands

### Agent Management

```bash
# Import / update an agent
orchestrate agents import -f agents/agent.yaml

# Deploy agent to production
orchestrate agents deploy -n <agent_name>

# Chat with your agent
orchestrate chat ask --agent-name <agent_name> "your question"

# Include reasoning trace
orchestrate chat ask --agent-name <agent_name> --include-reasoning "your question"
```

### Tool Management

```bash
# Import a Python tool
orchestrate tools import -k python -f tools/my-tool.py -r requirements.txt -a <app-id>
```

### Toolkit Management (MCP)

```bash
# Add a local Python MCP toolkit
orchestrate toolkits add \
  --kind mcp \
  --name toolkit_name \
  --description "desc" \
  --package-root ./mcp_server \
  --command "python server.py" \
  --tools "*" \
  --app-id "connection_id"

# Add from npm / PyPI
orchestrate toolkits add \
  --kind mcp \
  --name name \
  --description "desc" \
  --command "npx -y package@version" \
  --tools "*" \
  --app-id "connection_id"
```

### Connection Management

```bash
# Step 1: Create app-id
orchestrate connections add --app-id <my_app_id>

# Step 2: Configure connection type
orchestrate connections configure \
  --app-id <my_app_id> \
  --environment <draft|live> \
  -t team -k key_value

# Step 3: Set credentials
orchestrate connections set-credentials \
  --app-id <my_app_id> \
  --env <draft|live> \
  --env key1=val1 \
  --env key2=val2
```

---

## Troubleshooting

### Setup didn't run automatically

VS Code requires one-time permission to run workspace tasks automatically.
If you missed the prompt, allow it manually:

1. Open the Command Palette (`Cmd+Shift+P` / `Ctrl+Shift+P`)
2. Search for **"Tasks: Manage Automatic Tasks"**
3. Select **"Allow Automatic Tasks"**
4. Close and reopen the workspace

Or run the script directly in the terminal:

```bash
bash setup_orchestrate_env.sh
```

### Python 3.12+ not found

```
[ERROR] Python 3.12 or above is required but was not found on this system.
```

| Platform | Command |
|----------|---------|
| macOS (Homebrew) | `brew install python@3.12` |
| Ubuntu / Debian | `sudo apt install python3.12` |
| pyenv | `pyenv install 3.12 && pyenv global 3.12` |
| Direct download | https://www.python.org/downloads/ |

After installing, reopen VS Code and setup will re-run automatically.

### Virtual environment won't activate / broken state

```bash
rm -rf orchestrate_venv
bash setup_orchestrate_env.sh
```

---

## Support

- [watsonx Orchestrate Documentation](https://www.ibm.com/docs/en/watsonx/watson-orchestrate)
- [watsonx Orchestrate ADK Documentation](https://developer.watson-orchestrate.ibm.com/)

## License

See [LICENSE](LICENSE) for details.