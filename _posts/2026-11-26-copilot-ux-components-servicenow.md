---
layout: post
title: "Search and Request ServiceNow Catalog Items Inside Microsoft 365 Copilot with Copilot UX Components"
date: 2026-11-26
categories: [copilot-studio, channels]
agent_edition: declarative-agent
tags: [servicenow, microsoft-365-copilot, declarative-agents, copilot-ux-components, agent-builder, entra-id, connectors, authentication]
description: "Let users find ServiceNow catalog items by describing what they need, then complete and submit the item's real request form inside Microsoft 365 Copilot, using a Copilot connector and an SPFx-based Copilot UX component that SharePoint hosts."
author: suparna-banerjee23
image:
  path: /assets/posts/copilot-ux-components-servicenow/header.png
  alt: "Search and request: a catalog search, a results grid, a request form, and a submitted request inside Microsoft 365 Copilot chat"
  no_bg: true
---

IT service catalogs hold hundreds of items, each with its own request form. Users rarely know the product name. They know the job: *"I need to edit a short video."* A [Copilot connector](https://learn.microsoft.com/microsoft-365/copilot/connectors/overview) already lets Microsoft 365 Copilot find the right items by meaning, even when the user never names a product. Requesting one still means choosing an item and completing its form, and that takes more than a text answer.

One way to close that gap is with [Copilot UX components](https://learn.microsoft.com/sharepoint/dev/spfx/copilot/overview-copilot-apps), generally available since SharePoint Framework (SPFx) 1.24. Search results appear as a grid in the chat, and the item's real ServiceNow form opens and submits in the same conversation, as the signed-in user. **SharePoint hosts the component, so there's no separate host to provision.** Other approaches, such as MCP Apps, are covered at the end.

> Accurate as of November 2026. These products evolve quickly, so check the linked documentation for current capabilities and licensing.
{: .prompt-info }

## How the solution works

Two capabilities work together:

- **Semantic search over the connector's index.** A synced Copilot connector indexes the catalog into Microsoft 365, so users can describe their need instead of guessing keywords. Results respect the connector's permissions.
- **An interactive UI inside the chat.** A Copilot UX component is an SPFx component that Microsoft 365 Copilot renders in the conversation. A declarative agent opens it instead of answering in text, and the component uses the user's sign-in to act on the system of record.

![Diagram of the pattern: the user asks a declarative agent, which opens a SharePoint-hosted Copilot UX component. The component finds items through a Copilot connector index and, after the user submits, acts on the system of record as the signed-in user.](/assets/posts/copilot-ux-components-servicenow/pattern.png){: .shadow w="1440" h="720" }
_The pattern: find through the Copilot connector, act through a Copilot UX component._

Nothing here is specific to ServiceNow. Any system with a Copilot connector and an API can follow the same shape.

## See it in action

A project manager needs to edit a short product video for a client demo. She doesn't know which tool the company provides, so she asks the agent: *"Find me a list of available software for editing video."*

1. **Search.** A grid opens in the chat with the best matches (Camtasia, Adobe Creative Cloud, Snagit), each with a **Select** button. Nothing has changed in ServiceNow yet.
2. **Select.** She selects Camtasia, and its request form appears with the same fields as in the ServiceNow portal.
3. **Complete.** She fills in the form. Required fields are checked before **Submit** is allowed.
4. **Submit.** She gets a request number with a link to the request in ServiceNow, recorded with her as the requester.
5. **Search again.** The search bar stays in the UI, so she can look for something else without starting over.

{% include embed/video.html src='/assets/posts/copilot-ux-components-servicenow/servicenow-catalog-demo.mp4' poster='/assets/posts/copilot-ux-components-servicenow/servicenow-catalog-demo-poster.jpg' title='The Copilot UX component in action: grid, form built from ServiceNow, submit, and the request in ServiceNow' muted=true %}

## Under the hood: the ServiceNow example

This section is for readers who want to build it. The solution has five building blocks:

- **Copilot connector (synced):** the [ServiceNow Catalog connector](https://learn.microsoft.com/microsoft-365/copilot/connectors/servicenow-catalog-overview) indexes catalog items into Microsoft 365.
- **Pro-code declarative agent:** a [declarative agent](https://learn.microsoft.com/microsoft-365-copilot/extensibility/overview-declarative-agent) defined in the SPFx project rather than in Agent Builder, because the UI it calls must ship in the same package. If you're new to extending declarative agents, [this walkthrough on custom APIs and MCP in declarative agents]({% post_url 2025-12-10-custom-api-and-mcp-in-declarative-agents %}) is a good primer.
- **Copilot UX component:** the grid, form, and confirmation, plus the tool the agent calls.
- **Microsoft 365 Copilot Retrieval API:** [semantic search](https://learn.microsoft.com/microsoft-365/copilot/extensibility/api/ai-services/retrieval/overview) over the same index Copilot uses, returning structured results.
- **Microsoft Entra ID trusted by ServiceNow:** the component [calls Entra ID-secured APIs](https://learn.microsoft.com/sharepoint/dev/spfx/use-aadhttpclient) with the user's token, and ServiceNow is configured to accept that token and map it to its own user.

Here's how they connect. Path ① is read-only search through Microsoft Graph. Paths ② and ③ run only after the user clicks: the component calls the ServiceNow Service Catalog API directly with the user's token, first to load the item's form definition, then to submit the request.

![Detailed architecture across three zones: the user's browser running Microsoft 365 Copilot with the declarative agent and Copilot UX component; Microsoft 365 with the SharePoint App Catalog, Microsoft Entra ID, Microsoft Graph Retrieval API, and the Copilot connector index; and the ServiceNow instance with Entra ID OIDC trust, CORS rules, REST APIs, catalog items, and requests.](/assets/posts/copilot-ux-components-servicenow/architecture-servicenow.png){: .shadow w="1500" h="850" }
_The ServiceNow architecture, including the endpoints, permissions, and ServiceNow configuration. Select the image to enlarge it._

## Get the code

> **Sample:** [ServiceNow catalog in Microsoft 365 Copilot](https://github.com/microsoft/CopilotStudioSamples/tree/main/extensibility/copilot-ux-components/servicenow-catalog-copilot-sample) in the Copilot Studio Samples repository.
{: .prompt-tip }

It includes the SPFx project with the Copilot UX component and the declarative agent, plus PowerShell scripts that register the Entra ID app and [configure ServiceNow](https://github.com/microsoft/CopilotStudioSamples/tree/main/extensibility/copilot-ux-components/servicenow-catalog-copilot-sample#3-configure-servicenow) (OIDC trust and CORS rules). The sample is for learning and demos, so review security, error handling, and support requirements before you use it in production.

## Design decisions

**Use the connector to find, and the UI to act.** A synced connector makes the catalog findable, and a [federated connector](https://learn.microsoft.com/microsoft-365/copilot/connectors/prerequisites) queries it live. Either way, the connector provides discovery and retrieval. In this sample, the Copilot UX component adds the structured grid and interactive form used to select and request an item.

**Retrieve in the component, not from citations.** Passing Copilot's answer to the component doesn't work: a tool only receives the parameters the model writes, and citations aren't structured data. So the component runs its own retrieval and gets each item's identity as data. Copilot owns the conversation, and the component owns the data and the interaction.

**Let the source system define the form.** The form is generated from the item's ServiceNow variables, such as dropdowns, radio buttons, checkboxes, and reference fields. A new catalog item works without a code change.

**Tell Copilot what the user sees.** The component [shares its current state](https://learn.microsoft.com/sharepoint/dev/spfx/copilot/provide-context-to-copilot) (the results, the selected item, the request number) with Copilot, so follow-up questions such as *"compare these options"* work in the same conversation.

## Guardrails

- **A person confirms every write.** The agent can only open the UI. A request is submitted only when the user clicks **Submit**. For human approval in other agent actions, see [this human-in-the-loop pattern]({% post_url 2026-05-20-human-in-the-loop-custom-connector %}).
- **The system of record enforces access.** ServiceNow receives a short-lived user token, never a password, and applies that user's permissions to every call. Hiding a button is never the only control.
- **Search follows the connector's permissions.** Our demo connector is visible to everyone. In production, set it to **Only people with access to this data source**.

> **Permissions are tenant-wide.** API permissions approved for an SPFx solution (here, `ExternalItem.Read.All` for the Retrieval API and the ServiceNow scope) apply to every SPFx solution in the tenant, so review them with your security team.
{: .prompt-warning }

## Prerequisites and licensing

| Area | What you need |
|---|---|
| Licenses | A Microsoft 365 Copilot license for every user, developer, and tester, including for testing in the Copilot Workbench. Copilot UX components have no consumption-based charges, the Retrieval API is included for Copilot-licensed users, and synced connector indexing has no extra cost. See [Copilot UX components availability](https://learn.microsoft.com/sharepoint/dev/spfx/copilot/overview-copilot-apps) and [connector prerequisites](https://learn.microsoft.com/microsoft-365/copilot/connectors/prerequisites). |
| Clients | Copilot in a supported browser or desktop client. iOS and Android, including Teams mobile, aren't supported at general availability. |
| Microsoft 365 admin | An admin who can deploy the package to the SharePoint App Catalog and approve its API permissions, an AI Administrator to deploy the connector, and an admin to make the agent available to users. |
| Entra ID | An app registration that exposes a scope for ServiceNow. |
| ServiceNow | Admin access to configure the Entra ID (OIDC) trust and CORS rules. Each user's Entra ID identity must map to their ServiceNow user; in our setup, we matched on email. |
| Azure | None. |

## Other options

**API gateway.** You can route calls through a gateway such as [Azure API Management](https://learn.microsoft.com/azure/api-management/api-management-key-concepts) instead of calling ServiceNow directly. That's where we started. It suits environments where ServiceNow can't trust Entra ID tokens, or where you need central rate limits, logging, and policies. The trade-off is another service to run, and if it uses a service account, ServiceNow sees that account instead of the real user unless you pass the user's identity through.

**MCP Apps.** Microsoft 365 Copilot also renders [MCP Apps](https://learn.microsoft.com/microsoft-365-copilot/extensibility/plugin-mcp-apps), interactive UI delivered by an MCP server. That server can be hosted in two ways:

- **ServiceNow-hosted.** ServiceNow's MCP Server Console can [attach an MCP app to a tool](https://www.servicenow.com/docs/r/intelligent-experiences/create-an-mcp-app.html) ([getting started](https://www.servicenow.com/community/servicenow-otto-articles/getting-started-with-mcp-apps-in-mcp-server-console/ta-p/3581618)) and expose [AI Search as an MCP tool](https://www.servicenow.com/community/servicenow-otto-articles/turn-ai-search-into-an-mcp-tool-your-external-agents-can-call/ta-p/3605849). Calls to the ServiceNow MCP Server consume ServiceNow AI usage units (assists), as listed in the [ServiceNow Otto overview](https://www.servicenow.com/content/dam/servicenow-assets/public/en-us/doc-type/legal/servicenow-otto-overview.pdf). We haven't verified whether the available tools cover the full search, form, and submit experience.
- **Self-hosted.** You build, host, and pay for your own MCP server, which handles authentication to ServiceNow. The same UI can work in other MCP Apps hosts, including [Copilot Studio](https://learn.microsoft.com/microsoft-copilot-studio/agents-experience/mcp-apps).

We chose Copilot UX components for this sample because search runs on the Microsoft 365 index that Copilot already grounds on, SharePoint hosts the UI, and the user's Entra ID sign-in carries through to ServiceNow. For broader MCP trade-offs, see [this comparison of MCP servers and connectors]({% post_url 2026-01-29-compare-mcp-servers-pp-connectors %}).

## Resources

- [Build your first Copilot UX component](https://learn.microsoft.com/sharepoint/dev/spfx/copilot/get-started/build-your-first-copilot-app)
- [Access data from a Copilot UX component](https://learn.microsoft.com/sharepoint/dev/spfx/copilot/access-data)
- [Provide Copilot with context from your component](https://learn.microsoft.com/sharepoint/dev/spfx/copilot/provide-context-to-copilot)
- [Connect to Entra ID-secured APIs in SPFx](https://learn.microsoft.com/sharepoint/dev/spfx/use-aadhttpclient)
- [Copilot connector prerequisites and licensing](https://learn.microsoft.com/microsoft-365/copilot/connectors/prerequisites)

HR, facilities, finance, and access requests all fit the same pattern: anywhere people can describe what they need more easily than they can find it. Which process would you bring into Copilot chat first? Let us know in the comments.
