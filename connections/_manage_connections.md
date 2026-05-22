# Managing Connections

Use this document to create an app id, configure, set credentials, update and delete.
​

## Listing all connections

To list all existing connections in your environment, run the following command:

```BASH
orchestrate connections list
```

This command will display one or more tables, each corresponding to a different environment.
​

## Creating a connection and configuring it

orchestrate supports 9 different types of connections:

- Basic Auth
- Bearer Token
- API Key
- OAuth (Client Credentials)
- OAuth (Auth Code)
- OAuth (Implicit)
- OAuth (Password)
- OAuth (SSO/IDP Flow)
- Key-Value

Steps to create a connection:

Step 1: create an app id. (app-ids are unique)

```
orchestrate connections add --app-id <my_app_id>
```

Step 2: configure the app-id to one of the connection type. Example for key-value:

```
orchestrate connections configure --app-id <my_app_id> --environment <draft|live> -t team -k key_value
```

Step 3: set credentials to the app-id. Example for key-value:

```
orchestrate connections set-credentials --app-id <my_app_id> --env <draft|live> --env key1=val1 --env key2=val2
```

## Updating a connection

To update a connection, simply run the import command again and use the same app-id of the connection that you want to update.

```BASH
orchestrate connections import --file <path to file with the same --app-id <name of the connection that you want to update>
```

## Deleting a connection

To remove a connection, simply run the following command. Be aware that deleting the connection will also delete all associated configurations.

```BASH
orchestrate connections remove --app-id <my_app_id>
```

## Exporting connections

Use the orchestrate connections export command to export a connection configuration from an existing Orchestrate environment. The exported data is saved as a YAML file, which contains the connection object and associated configuration details.

```BASH
orchestrate connections export -a <app_id> -o <output_file>.yml
```

​
