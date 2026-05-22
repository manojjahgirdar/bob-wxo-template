# Managing tools

Use this documentation to list, export, update, and delete tools.

## Tools overview

Tools are essential components of agents, enabling them to perform actions such as querying data, creating documents, or executing transactions on behalf of users. Some tools might require a connection to work properly.

The watsonx Orchestrate ADK includes a set of built-in tools you can use in agents. These tools are versatile and apply to many scenarios.

Custom tools can come from:

- **OpenAPI:** Use OpenAPI tools to quickly consume remote web services that include an OpenAPI specification file on watsonx Orchestrate. For more information, see Authoring OpenAPI based tools.
- **Python:** Python tools give you flexibility and power to extend agent functionality in watsonx Orchestrate, especially when combined with agentic workflows. For more information, see Authoring Python-Based Tools.
- **Agentic workflows:** An agentic workflow acts as a tool with built-in agentic capabilities and automations. It supports complex orchestration of multiple agents, tools, and people. For more information, see Authoring agentic workflow tools.
- **Langflow:** Langflow lets you visually design, test, and deploy AI applications with a drag-and-drop interface. You can build tools in Langflow and then import them into watsonx Orchestrate. For more information, see Authoring Langflow tools.

## Python-Based Tools

Python tools are one of the most flexible and powerful ways to extend agent functionality in watsonx Orchestrate, especially when combined with agentic workflows.

A Python tool consists of one or more Python files. Within these files, you define one or more functions and annotate them with the `@tool` decorator to expose them to Orchestrate.

Example:

```python
#test_tool.py
from ibm_watsonx_orchestrate.agent_builder.tools import tool


@tool(
    name="Name_of_the_tool",
    description="Description of the tool."
)
def my_tool(input: str) -> str:
    """Executes the tool's action based on the provided input.

    Args:
        input (str): The tool's input.

    Returns:
        str: The tool's output.
    """

    #functionality of the tool

    return f"Hello, {input}"
```

## For example, a pre-invoke plug-in is declared inline like this:

```python
@tool(description="input plugin tool", kind=PythonToolKind.AGENTPREINVOKE)
def my_preinvoke_plugin(...):
    ...
```

## For example, a post-invoke plug-in is declared inline like this:

```python
@tool(description="output plugin tool", kind=PythonToolKind.AGENTPOSTINVOKE)
def my_postinvoke_plugin(...):
    ...
```

For more about plugins refer the [_managing_plugins.md](tools/plugins/_managing_plugins.md)

## Auto discover tools

The ADK can convert ordinary Python files into Python tools that are ready to be uploaded to Orchestrate. The process automatically imports and adds a @tool decorator and generates a docstring for functions in the source file.
For docstring generation, an LLM is invoked, so the command requires an environment (.env) file with valid credentials for Groq, watsonx, or Orchestrate. To convert a Python file, use the following command:

```BASH
orchestrate tools auto-discover --file path\to\python\file --output path\to\output\file --env-file .env --llm groq/openai/gpt-oss-120b --function name_of_function1 --function name_of_function2
```

## Importing python based tool

To import a Python tool use the orchestrate tools import command using the -f flag to specify which python file contains your tool definitions. Each @tool annotated in the given file will be exposed as a tool within your active watsonx Orchestrate environment.

It is recommended to include only a single `@tool` annotated function per file so that tools can be imported independently.

```BASH
orchestrate tools import -k python -f my-tool.py -r requirements.txt -a <app-id if connection exists>
```

## Adding dependency

If your Python function relies on external libraries or packages, you can ensure your tool works correctly by specifying these dependencies in the `requirements.txt` file.

## Using complex input and output args with pydantic

Python tools support input and output arguments based on any native Python type from the typings package and classes which extend BaseModel from the popular library Pydantic.

Example:

```python
import requests
from ibm_watsonx_orchestrate.agent_builder.tools import tool
from pydantic import BaseModel

class InputExample(BaseModel):
    sample: Optional[str] = Field(None, description="description of my field")

class OutputExample(BaseModel):
    result: Optional[str] = Field(None, description="description of my result field")

@tool
def fetch_url(example: InputExample, endpoint: str) -> OutputExample:
    """Executes a GET request against a given endpoint to fetch its contents.

    Args:
        example: An example input object that takes a sample
        endpoint: an example endpoint

    Returns:
        OutputExample: the example output
    """

    #functionality of the tool

    return OutputExample(result=requests.get(endpoint).text)
```

## Securely providing credentials to the tools

Python tools are compatible with the watsonx Orchestrate Connections framework. A connection represents a dependency on an external service and are a way to associate credentials to a tool such as those for Basic, Bearer, API Key, OAuth, or IDP SSO based authentication flows. Python tools also support key_value connections which as the name implies are arbitrary dictionaries of keys and values which can be used to pass in credentials for any authorization scheme which does not match one of the existing native schemes.

Connections are referenced by something known as an application id (or app_id). This app_id is the unique identifier of a connection. OpenAPI connections can have at most one Connection’s app_id associated to them.

Refer **_managing_connections.md** to create a key_value connection.

Example:

```python
from ibm_watsonx_orchestrate.agent_builder.tools import tool
from ibm_watsonx_orchestrate.agent_builder.connections import ConnectionType
from ibm_watsonx_orchestrate.run import connections

MY_APP_ID='app-id'

@tool(
    name = "",
    description = "",
    expected_credentials=[
        {"app_id": MY_APP_ID, "type": ConnectionType.KEY_VALUE}
    ]
)
def my_tool():
    """Executes a GET request against a given endpoint to fetch its contents.

    Returns:
        OutputExample: the example output
    """
    headers = {
        'Content-Type': 'application/json',
        'Accept': 'application/json'
    }

    conn = connections.key_value(MY_APP_ID)
    url = conn.get("url")
    headers['x-api-key'] = conn.get("api_key")

    response = requests.post(
        url,
        headers=headers,
        json={}
    )
    response.raise_for_status()
    return response.json()['result']
```

## Listing a tool

```BASH
orchestrate tools list
```

## Removing tools

```BASH
orchestrate tools remove -n <tool-name>
```