# Managing toolkits

Use this document to create, import, list, export, update and delete MCP toolkits.

Toolkits are collections of tools that must be imported or removed as a single unit. Currently, watsonx Orchestrate supports one type of toolkit: the Model Context Protocol (MCP).

## Supported toolkit formats

watsonx Orchestrate supports MCP toolkits built using the stdio transport, implemented in either Python or Node.js. These toolkits run inside the Orchestrate runtime, similar to standalone Python tools. You can import MCP toolkits from:

- npm (for Node.js)
- PyPI (for Python)
- Local filesystem (without publishing to a package registry)
- Remote MCP server
​

## Tool naming convention

When you import a toolkit, Orchestrate exposes each tool within it individually using the naming format:

```
toolkit_name:tool_name
```

## Importing local MCP toolkits

Use the orchestrate toolkits add command to add a local MCP toolkit into your environment.

Example: Adding from pypi

```
# Setup connection if not already set
orchestrate connections add -a tavily
for env in draft live; do
    orchestrate connections configure -a tavily --env $env --type team --kind key_value
    orchestrate connections set-credentials -a tavily --env $env -e "TAVILY_API_KEY=$TAVILY_API_KEY"
done

# Import the toolkit
# Note this is a third party mcp server for illustrative purposes only, use the npm variant for production use
orchestrate toolkits add --kind mcp \
  --name tavily \
  --description "Search the internet" \
  --command "pipx  -y mcp-tavily@0.1.10" \
  --tools "*"  \
  --app-id tavily
```

Example: Adding from npm

```
# Setup connection if not already set
orchestrate connections add -a tavily
for env in draft live; do
    orchestrate connections configure -a tavily --env $env --type team --kind key_value
    orchestrate connections set-credentials -a tavily --env $env -e "TAVILY_API_KEY=$TAVILY_API_KEY"
done

# Import the toolkit
orchestrate toolkits add --kind mcp \
    --name tavily \
    --description "Search the internet" \
    --command "npx -y tavily-mcp@0.1.3" \
    --tools "*"  \
    --app-id tavily
```

Example: Local python

When building a Python-based MCP server locally, use the `toolkits` directory and create a new directory inside it. Add the logic to a `.py` file, place a `requirements.txt` file at the root of the folder specified by the `--package-root` flag. This file should list all required dependencies, and your server script should include the logic to start the MCP server.
Here’s a minimal example of the expected folder structure:

```
─── mcp_server/
    └── server.py
    └── requirements.txt
```

This setup ensures watsonx Orchestrate can correctly install dependencies and run your MCP server during tool execution.

```
# Setup connection if not already set
orchestrate connections add -a my_connection
for env in draft live; do
    orchestrate connections configure -a my_connection --env $env --type team --kind key_value
    orchestrate connections set-credentials -a my_connection --env $env -e "SECURE_ENVIRONMENT_VARIABLE=value"
done

# Import the toolkit
orchestrate toolkits add \
    --kind mcp \
    --name toolkit_name \
    --description "does something innovative" \
    --package-root ./mcp_server \
    --command "python server.py" \
    --tools "*" \
    --app-id "my_connection"
```

## Importing remote mcp toolkits

Remote MCP integration lets you connect watsonx Orchestrate to external toolkits hosted on remote servers. Use this setup when your tools live outside your local environment, such as in cloud services or third-party APIs. You can import and manage them using the ADK CLI.

Command:

```
orchestrate toolkits add --kind mcp --name <toolkit-name> --description <toolkit-description>  --url <toolkit-url>  --transport <protocol-for-remote-mcp> --tools <tools>  --app-id <connection>
```

Example: Importing a SSE MCP server

```
orchestrate toolkits add --kind mcp --name coingecko --description "coingecko toolkit"  --url "https://mcp.api.coingecko.com/sse"  --transport "sse" --tools "get_range_coins_market_chart"
```

Example: Importing a Streamable-http MCP server

```
orchestrate toolkits add --kind mcp --name github --description "remote description"  --url "https://api.githubcopilot.com/mcp/"  --transport "streamable_http" --tools "list-issues"  --app-id "mcpgithub"
```

## Listing toolkits

Use the orchestrate tools list command to list all tools in your environment. You can also use the --verbose (-v) flag to get detailed information about each tool in JSON format.

```
orchestrate toolkits list -v
```

Exporting remote MCP toolkits with the ADK CLI enables you to package and distribute custom tool integrations for watsonx Orchestrate. This process ensures consistent agent workflows across environments and simplifies deployment for development, testing, or production. Use this capability when you need to share toolkits with other teams, migrate configurations, or maintain version control for your MCP integrations.

## Exporting remote MCP toolkits using ADK CLI

Use the ADK CLI to export a remote MCP toolkit configuration for deployment or integration.

```
orchestrate toolkits export -n my-toolkit -o my-toolkit.zip
```

## Updating toolkits

Unlike tools, it is not possible to update a toolkit. Instead, the toolkit must first be removed, and then reimported again as shown in the following example.

1. Delete the existing toolkit

    ```
    orchestrate toolkits remove -n my-toolkit-name
    ```

2. Import the toolkit with the new specs

    ```
    orchestrate toolkits add \
        --kind mcp \
        --name my-toolkit-name \
        --description "helps you talk to the manager" \
        --package-root /path/to/folder \
        --command '["node", "dist/index.js", "--transport", "stdio"]' \
        --tools "*" \
        --app-id "my_app_id" 
    ```

3. Import all agents that use the toolkit.