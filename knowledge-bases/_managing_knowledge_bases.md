# Managing knowledge bases

Use this document to list knowledge bases, create a knowledge base, configure generation options, check knowledge base status, update, export and delete.

## Listing knowledge bases

To list all knowledge bases, run the following command:

```BASH
orchestrate knowledge-bases list
```

## Importing knowledge base

To import a knowledge base, run the import command using the knowledge base name.

```BASH
orchestrate knowledge-bases import -f <path to knowledge base file that you want to update>
```

## Configuring generation options

​With the ADK, you can further fine-tune how your agent uses knowledge through the conversational_search_tool configuration in your knowledge base.
You can apply these settings to both built-in Milvus knowledge bases and external knowledge bases. Below are the configurable options available within the conversational_search_tool section:
| Parameter | Description |
|-----------|-------------|
| `prompt_instruction` | Set this under generation. If specified, this instruction will be included in the prompt sent to the language model to guide response generation. |
| `max_docs_passed_to_llm` | Set this under generation. If specified, define the maximum number of documents passed to the LLM. This field accepts values from 1 to 20. |
| `generated_response_length` | Set this under generation to one of Concise, Moderate or Verbose. This setting adjusts the prompt to request responses of the specified length. If not set, the default is Moderate. |
| `idk_message` | Set this under generation. Defines the fallback message sent to the user when the knowledge base cannot provide an answer. |
| `retrieval_confidence_threshold` | Set this under confidence_thresholds to one of Off, Lowest, Low, High or Highest. This threshold determines the minimum confidence required that the retrieved documents answer the user's query. If the confidence is below the threshold, the agent will return a default "I don't know" response instead of generating a response. The default is "Low". |
| `response_confidence_threshold` | Set this under confidence_thresholds to one of Off, Lowest, Low, High or Highest. This threshold evaluates the confidence that both the generated response and the retrieved documents answer the user's query. If the confidence is below the threshold, the agent will return a default "I don't know" response. The default is Low. |
| `query_rewrite` | If enabled, the user's query is rewritten using the context of the conversation to support multi-turn interactions. This setting is enabled by default. |
| `citations_shown` | Set this under citations. Use the citations_shown parameter to control how many citations appear during the interaction. Set a specific number to define the maximum citations displayed. Use 0 to hide all citations, or -1 to show every available citation. If not set, the default is -1, which means all available citations will be displayed |

Example:

```yaml
spec_version: v1
kind: knowledge_base 
name: knowledge_base_name
description: |
   A description of what information this knowledge base addresses
documents:
   - "/file-path-1.pdf"
   - "relative-path/file-path-2.pdf"
conversational_search_tool:
   generation:
      prompt_instruction: Custom instruction
      max_docs_passed_to_llm: 10
      generated_response_length: Moderate
      idk_message: I'm sorry, I don't have enough information to answer that right now. Could you please rephrase or provide more details?
   confidence_thresholds:
      retrieval_confidence_threshold: Low
      response_confidence_threshold: Low
   query_rewrite:
      enabled: True
   citations:
      citations_shown: -1
```


## Getting knowledge base status

To get the status of an existing knowledge base, run the following command. For built-in knowledge bases, this will include a Ready property, which denotes whether your index has been successfully created and the knowledge base is ready to use:

```BASH
orchestrate knowledge-bases status --name my-base-name
```

## Updating knowledge base

To update a knowledge base, run the import command again using the same knowledge base name as the knowledge base you want to update.

```BASH
orchestrate knowledge-bases import -f <path to knowledge base file that you want to update>
```
​

## Removing knowledge base

To remove an existing knowledge base, run the following command:

```BASH
orchestrate knowledge-bases remove --name my-base-name
```
​

## Exporting knowledge bases

Use the orchestrate knowledge-bases export command to export a knowledge base specification file YAML configuration from your active environment.

```BASH
orchestrate knowledge-bases export -n <knowledge-base-name> -o <output-path>.yaml
```
