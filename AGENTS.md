# AGENTS.md

This file provides guidance to agents when working with code in this repository.

## Development Workflow

When building watsonx Orchestrate agents, follow this workflow:

1. **Brainstorm:** Collect required information about the use case from the user
2. **Plan:** Provide architecture plan (single/multi-agent, tools, knowledge bases, connections, guardrails, plugins) and get user approval
3. **Implement:** Build features step-by-step, getting user review after each step completion
4. **Deploy & Test:** Import agent then deploy then test with user

## Project Structure

This is a watsonx Orchestrate partner accelerator template with a specific folder structure defined in `workspace_config.yaml`:
- `agents/` - Agent YAML definitions (see `agents/_managing_agents.md` and `agents/agent.yaml` for structure/template with icons, welcome messages, and starter prompts)
- `tools/` - Custom tool implementations (see `tools/_managing_tools.md` and `tools/plugins/*` for plugins)
- `connections/` - Connection configurations (see `connections/_manage_connections.md`)
- `knowledge-bases/` - Knowledge base YAML definitions (see `knowledge-bases/_managing_knowledge_bases.md`)
- `toolkits/` - MCP toolkit implementations (see `toolkits/_managing_toolkits.md`)
- `models/` - External model configurations (see `models/_managing_external_models.md`)

**Before creating any artifacts, refer to the corresponding `_managing_*.md` file in each directory for detailed instructions.**

## Python Environment

**CRITICAL:** All Python commands must be run using the virtualenv from `orchestrate_venv` directory:
```bash
source orchestrate_venv/bin/activate  # Activate virtualenv before running any Python/orchestrate commands
```

## Critical CLI Commands

**Agent Management:**
```bash
# Import/update agent (same command for both)
orchestrate agents import -f <path-to-agent-file>

# Deploy to production
orchestrate agents deploy -n <agent_name>

# Chat with agent (include --include-reasoning for trace)
orchestrate chat ask --agent-name <agent_name> "question"
```

**Tool Management:**
```bash
# Import Python tool (single @tool per file recommended)
orchestrate tools import -k python -f my-tool.py -r requirements.txt -a <app-id>

# Auto-discover converts Python files to tools (requires .env with LLM credentials)
orchestrate tools auto-discover --file path/to/file --output path/to/output --env-file .env --llm groq/openai/gpt-oss-120b --function func_name
```

**Toolkit Management (MCP):**
```bash
# Add local Python MCP toolkit (requires requirements.txt at package-root)
orchestrate toolkits add --kind mcp --name toolkit_name --description "desc" --package-root ./mcp_server --command "python server.py" --tools "*" --app-id "connection_id"

# Add from npm/pypi (example: tavily search)
orchestrate toolkits add --kind mcp --name tavily --description "Search the internet" --command "npx -y tavily-mcp@0.1.3" --tools "*" --app-id tavily

# CRITICAL: --command must be exact or toolkit will fail
# If unsure of command: check watsonx-orchestrate-adk-docs → ask user → search web
# Toolkits cannot be updated - must remove then re-add, then re-import all agents using it
```

**Connection Management (3-step process for EACH environment):**
```bash
# Step 1: Create app-id (must be unique, only once)
orchestrate connections add --app-id <my_app_id>

# Step 2 & 3: Configure and set credentials for BOTH draft AND live environments
# Draft environment
orchestrate connections configure --app-id <my_app_id> --environment draft -t team -k key_value
orchestrate connections set-credentials --app-id <my_app_id> --environment draft -e key1=val1 -e key2=val2

# Live environment (required for deployed agents to access connection)
orchestrate connections configure --app-id <my_app_id> --environment live -t team -k key_value
orchestrate connections set-credentials --app-id <my_app_id> --environment live -e key1=val1 -e key2=val2
```

## Non-Obvious Patterns

**Connection Credentials Flag Confusion:**
- `--environment` (or `--env`) specifies draft|live environment
- `-e` flag sets actual key=value credential pairs
- Example: `orchestrate connections set-credentials --app-id my_app --environment live -e api_key=SECRET`
- Using `--env` for credentials will fail silently

**Agent YAML Structure:**
- `spec_version: v1` is required
- `kind: native` for standard agents
- `style: default` is the standard style
- Default LLM is `groq/openai/gpt-oss-120b` (GPT-OSS-120b via Groq for fast inference)
- Instructions must include specific constraints for GPT-OSS-120b (see template in `agents/agent.yaml`)
- Icon must be inline SVG in YAML (not file reference)
- Welcome message limited to 100 characters maximum

**GPT-OSS-120b Model Quirks:**
- Does NOT use standard watsonx Orchestrate system prompt
- Prefers internal knowledge over knowledge bases unless explicitly instructed otherwise
- Requires explicit markdown link formatting instruction: `[link](url)`
- Needs reasoning depth limits (max 3 steps) to prevent runaway reasoning
- Must be told to identify as watsonx Orchestrate agent
- Does not follow Agent styles automatically

**Tool Naming Convention:**
- Agent/tool names must use snake_case (not camelCase)
- No spaces or special characters allowed
- MCP toolkit tools are exposed as: `toolkit_name:tool_name`

**Python Tool Requirements:**
- Use `@tool` decorator from `ibm_watsonx_orchestrate.agent_builder.tools`
- Docstrings must follow Google-style format (used by LLM for tool selection)
- Single `@tool` per file is recommended for independent imports
- Pydantic BaseModel supported for complex input/output types

**Connection Integration:**
- Python tools reference connections via `app_id` in `expected_credentials`
- Access credentials using `connections.key_value(MY_APP_ID).get("key")`
- OpenAPI tools can have at most one Connection's app_id

**Knowledge Base Configuration:**
- Default embeddings model: `virtual-model/openai/text-embedding-3-small`
- Documents can be local paths or URLs
- Description is critical for agent routing decisions

**Best Practices from Documentation:**
- Agents with LLaMA-based LLMs perform best with ≤10 tools/collaborators
- For complex cases, break into smaller subproblems with collaborator agents
- Tool schemas should be simple - avoid many parameters or deeply nested types
- Descriptions act as routing instructions - be specific about when to use artifacts
- Include trigger conditions, actions, and restrictions in descriptions
- Use domain-specific language that matches agent persona

**MCP Toolkit Structure (Python):**
```
mcp_server/
├── server.py
└── requirements.txt
```
Requirements.txt must be at package-root level specified by `--package-root` flag.