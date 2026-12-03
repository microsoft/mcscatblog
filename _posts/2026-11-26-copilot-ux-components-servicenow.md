---
layout: post
title: "Search and Request ServiceNow Catalog Items Inside Microsoft 365 Copilot with Copilot UX Components"
date: 2026-11-26
categories: [copilot-studio, channels]
agent_edition: declarative-agent
tags: [servicenow, microsoft-365-copilot, declarative-agents, copilot-ux-components, agent-builder, entra-id, connectors, authentication]
description: "Let users find ServiceNow catalog items by describing what they need, then complete and submit a request form generated from the item's ServiceNow definition inside Microsoft 365 Copilot, using a Copilot connector and an SPFx-based Copilot UX component that SharePoint hosts."
author: suparna-banerjee23
image:
  path: /assets/posts/copilot-ux-components-servicenow/header.png
  alt: "Search and request: a catalog search, a results grid, a request form, and a submitted request inside Microsoft 365 Copilot chat"
  no_bg: true
---

IT service catalogs hold hundreds of items, each with its own request form. Users rarely know the product name. They know the job: *"I need to edit a short video."* A [Copilot connector](https://learn.microsoft.com/microsoft-365/copilot/connectors/overview) already lets Microsoft 365 Copilot find the right items by meaning, even when the user never names a product. Requesting one still means choosing an item and completing its form, and that takes more than a text answer.

One way to close that gap is with [Copilot UX components](https://learn.microsoft.com/sharepoint/dev/spfx/copilot/overview-copilot-apps), generally available since SharePoint Framework (SPFx) 1.24. Search results appear as a grid in the chat, and a request form generated from the item's ServiceNow definition opens and submits in the same conversation, as the signed-in user. **SharePoint hosts the component, so there's no separate host to provision.** Other approaches, such as MCP Apps, are covered at the end.

> Accurate as of November 2026. These products evolve quickly, so check the linked documentation for current capabilities and licensing.
{: .prompt-info }

## What the solution needs to do

- **Turn a description into catalog items.** "I need to edit a video" has to become a short list of identifiable ServiceNow items the user can choose from.
- **Support each item's form without a hard-coded screen per item.** Catalog items have different fields, and new items are added over time.
- **Run requests as the real user.** ServiceNow should apply that person's access and record them as the requester.
- **Keep a person in control of every write.** Nothing is submitted to ServiceNow unless the user chooses to.

## How the solution works

Two capabilities work together:

- **Semantic search over a synced connector's index.** The connector indexes catalog items into Microsoft 365. The component then searches that index by meaning and gets back relevant items, including the metadata that identifies each ServiceNow item, so it can show them in a grid and load the selected item's form.
- **An interactive UI inside the chat.** A Copilot UX component is an SPFx component that Microsoft 365 Copilot renders in the conversation. A declarative agent opens it instead of answering in text, and the component uses the user's sign-in to act on the system of record.

![Diagram of the pattern: the user asks a declarative agent, which opens a SharePoint-hosted Copilot UX component. The component finds items through a Copilot connector index and, after the user submits, acts on the system of record as the signed-in user.](/assets/posts/copilot-ux-components-servicenow/pattern.png){: .shadow w="1440" h="720" }
_The pattern: find through the Copilot connector, act through a Copilot UX component._

Nothing here is specific to ServiceNow. Any system with a Copilot connector and an API can follow the same shape.

## See it in action

A project manager needs to edit a short product video for a client demo. She doesn't know which tool the company provides, so she asks the agent: *"Find me a list of available software for editing video."*

1. **Search.** A grid opens in the chat with the best matches (Camtasia, Adobe Creative Cloud, Snagit), each with a **Select** button. Nothing has changed in ServiceNow yet.
2. **Select.** She selects Camtasia, and a request form generated from the item's ServiceNow variables appears.
3. **Complete.** She fills in the form. Required fields are checked before **Submit** is allowed.
4. **Submit.** She gets a request number with a link to the request in ServiceNow, recorded with her as the requester.
5. **Search again.** The search bar stays in the UI, so she can look for something else without starting over.

{% include embed/video.html src='/assets/posts/copilot-ux-components-servicenow/servicenow-catalog-demo.mp4' poster='/assets/posts/copilot-ux-components-servicenow/servicenow-catalog-demo-poster.jpg' title='The Copilot UX component in action: grid, generated request form, submit, and the request in ServiceNow' muted=true %}

## Under the hood: the ServiceNow example

This section is for readers who want to build it. The solution has five building blocks:

- **Copilot connector (synced):** the [ServiceNow Catalog connector](https://learn.microsoft.com/microsoft-365/copilot/connectors/servicenow-catalog-overview) indexes catalog items into Microsoft 365.
- **Pro-code declarative agent:** a [declarative agent](https://learn.microsoft.com/microsoft-365-copilot/extensibility/overview-declarative-agent) defined in the SPFx project rather than in Agent Builder, because the UI it calls must ship in the same package. If you're new to extending declarative agents, [this walkthrough on custom APIs and MCP in declarative agents]({% post_url 2025-12-10-custom-api-and-mcp-in-declarative-agents %}) is a good primer.
- **Copilot UX component:** the grid, form, and confirmation, plus the tool the agent calls.
- **Microsoft 365 Copilot Retrieval API:** [semantic search](https://learn.microsoft.com/microsoft-365/copilot/extensibility/api/ai-services/retrieval/overview) over the same index Copilot uses, returning structured results.
- **Microsoft Entra ID trusted by ServiceNow:** the component [calls Entra ID-secured APIs](https://learn.microsoft.com/sharepoint/dev/spfx/use-aadhttpclient) with the user's token. ServiceNow is configured to accept that token and map it to its own user, as described in the sample's [Configure ServiceNow](https://github.com/microsoft/CopilotStudioSamples/tree/main/extensibility/copilot-ux-components/servicenow-catalog-copilot-sample#3-configure-servicenow) steps.

Here's how they connect. Path ① is read-only search through Microsoft Graph. Paths ② and ③ run only after the user clicks: the component calls the ServiceNow Service Catalog API directly with the user's token, first to load the item's form definition, then to submit the request.

![Detailed architecture across three zones: the user's browser running Microsoft 365 Copilot with the declarative agent and Copilot UX component; Microsoft 365 with the SharePoint App Catalog, Microsoft Entra ID, Microsoft Graph Retrieval API, and the Copilot connector index; and the ServiceNow instance with Entra ID OIDC trust, CORS rules, REST APIs, catalog items, and requests.](/assets/posts/copilot-ux-components-servicenow/architecture-servicenow.png){: .shadow w="1500" h="850" }
_The ServiceNow architecture, including the endpoints, permissions, and ServiceNow configuration. Select the image to enlarge it._

## Get the code

The full solution is available as a sample in the Copilot Studio Samples repository: [ServiceNow catalog in Microsoft 365 Copilot](https://github.com/microsoft/CopilotStudioSamples/tree/main/extensibility/copilot-ux-components/servicenow-catalog-copilot-sample). It includes the SPFx project with the Copilot UX component and the declarative agent, plus PowerShell scripts that register the Entra ID app and configure ServiceNow. The sample is for learning and demos, so review security, error handling, and support requirements before you use it in production.

## Design decisions

### A synced connector for discovery

This sample uses a synced connector with the Microsoft 365 Copilot Retrieval API. A [federated connector](https://learn.microsoft.com/microsoft-365/copilot/connectors/federated-connectors-overview) is also an option: it doesn't index content or provide search by itself, but calls the tools of the source's MCP server at request time. ServiceNow has [AI Search for service catalogs](https://www.servicenow.com/docs/r/servicenow-platform/service-catalog/config-ai-search-cat.html), and MCP Server Console can [expose an existing AI Search profile as an MCP tool](https://www.servicenow.com/community/servicenow-otto-articles/turn-ai-search-into-an-mcp-tool-your-external-agents-can-call/ta-p/3605849), so a federated connector could search the catalog live.

We chose the synced connector because the component searches through the Retrieval API, which covers only indexed content. It searches by meaning on the Microsoft 365 index and returns item identities as data, without depending on ServiceNow's search setup or an MCP integration. The trade-off is freshness: indexed content updates through scheduled crawls, and the ServiceNow Catalog connector [syncs user criteria and identity changes during full crawls](https://learn.microsoft.com/microsoft-365/copilot/connectors/servicenow-catalog-overview), whereas a federated tool checks permissions in ServiceNow on each request. Requesting is authorized separately anyway, because ServiceNow checks the user's token on every call the component makes. Our demo connector is visible to everyone, so for production, set it to **Only people with access to this data source** so search results follow ServiceNow user criteria.

### Retrieval inside the component

The agent passes the component a short natural-language query. It can also pass an item's ID, but only when its own knowledge returns exactly one clearly matching item, and the component accepts only a well-formed ID. The component then runs the search itself and gets structured results for the grid and form.

We chose this split because the UI needs exact item identities to load forms and submit requests. Getting them as data from the Retrieval API avoids depending on the model to copy IDs from its answer, and keeps Copilot's response short. The trade-off is a second retrieval alongside Copilot's own grounding, so the grid and Copilot's text can occasionally differ. The agent's instructions handle that by not listing items in text when it opens the grid.

### Forms generated from ServiceNow variables

To support each item's form without a separate screen, the component builds the form from the item's variables returned by the ServiceNow API. It supports common types such as text, number, choice, radio, checkbox, date, and reference fields. For anything it can't handle (an unsupported mandatory variable, a mandatory attachment, or an item that can't be ordered), it shows a link to the item in the ServiceNow portal instead. It doesn't reproduce ServiceNow UI policies, client scripts, or dependent-field behavior.

### Submit only from the UI

The agent's only tool opens the component. There's no model-invoked submit tool, so a request is sent to ServiceNow only when the user clicks **Submit**. ServiceNow receives a short-lived user token, never a password, and applies that user's permissions to every call. For human approval in other agent actions, see [this human-in-the-loop pattern]({% post_url 2026-05-20-human-in-the-loop-custom-connector %}).

### Tell Copilot what the user sees

The component [shares its current state](https://learn.microsoft.com/sharepoint/dev/spfx/copilot/provide-context-to-copilot) (the results, the selected item, the request number) with Copilot, so follow-up questions such as *"compare these options"* work in the same conversation.

## Prerequisites and licensing

- **Licenses:** a Microsoft 365 Copilot license for every user, developer, and tester, including for testing in the Copilot Workbench. Copilot UX components have no consumption-based charges, the Retrieval API is [included for Copilot-licensed users](https://learn.microsoft.com/microsoft-365/copilot/extensibility/api/ai-services/retrieval/overview#licensing), and synced connector indexing has no extra cost. See [Copilot UX components availability](https://learn.microsoft.com/sharepoint/dev/spfx/copilot/overview-copilot-apps) and [connector prerequisites](https://learn.microsoft.com/microsoft-365/copilot/connectors/prerequisites).
- **Clients:** Copilot in a supported browser or desktop client. iOS and Android, including Teams mobile, aren't supported at general availability.
- **Microsoft 365 admin:** an admin who can deploy the package to the SharePoint App Catalog and approve its API permissions, an AI Administrator to deploy the connector, and an admin to make the agent available to users.
- **Entra ID:** an app registration that exposes a scope for ServiceNow.
- **ServiceNow:** admin access to configure the Entra ID (OIDC) trust and CORS rules. Each user's Entra ID identity must map to their ServiceNow user; in our setup, we matched on email.

> **Permissions are tenant-wide.** API permissions approved for an SPFx solution (here, `ExternalItem.Read.All` for the Retrieval API and the ServiceNow scope) apply to every SPFx solution in the tenant, so review them with your security team.
{: .prompt-warning }

## Other option: MCP Apps

Microsoft 365 Copilot also renders [MCP Apps](https://learn.microsoft.com/microsoft-365-copilot/extensibility/plugin-mcp-apps), interactive UI delivered by an MCP server. Copilot still runs the conversation and follows your agent's instructions; the difference is where the server, its tools, and the UI live:

- **ServiceNow-hosted.** ServiceNow's MCP Server Console can [attach an MCP app to a tool](https://www.servicenow.com/docs/r/intelligent-experiences/create-an-mcp-app.html) ([getting started](https://www.servicenow.com/community/servicenow-otto-articles/getting-started-with-mcp-apps-in-mcp-server-console/ta-p/3581618)). There's no server for you to host, but the tools and UI are built and managed in ServiceNow, and calls to the ServiceNow MCP Server consume ServiceNow AI usage units (assists), as listed in the [ServiceNow Otto overview](https://www.servicenow.com/content/dam/servicenow-assets/public/en-us/doc-type/legal/servicenow-otto-overview.pdf). We haven't verified whether the available tools cover the full search, form, and submit experience.
- **Self-hosted.** You build, host, and pay for your own MCP server, which handles authentication to ServiceNow. You control the tools and UI, and the same UI can work in other MCP Apps hosts, including [Copilot Studio](https://learn.microsoft.com/microsoft-copilot-studio/agents-experience/mcp-apps).

With Copilot UX components, by comparison, SharePoint hosts the UI and there's no MCP server to run. For broader MCP trade-offs, see [this comparison of MCP servers and connectors]({% post_url 2026-01-29-compare-mcp-servers-pp-connectors %}).

## Resources

- [Build your first Copilot UX component](https://learn.microsoft.com/sharepoint/dev/spfx/copilot/get-started/build-your-first-copilot-app)
- [Access data from a Copilot UX component](https://learn.microsoft.com/sharepoint/dev/spfx/copilot/access-data)
- [Provide Copilot with context from your component](https://learn.microsoft.com/sharepoint/dev/spfx/copilot/provide-context-to-copilot)
- [Connect to Entra ID-secured APIs in SPFx](https://learn.microsoft.com/sharepoint/dev/spfx/use-aadhttpclient)
- [Copilot connector prerequisites and licensing](https://learn.microsoft.com/microsoft-365/copilot/connectors/prerequisites)

HR, facilities, finance, and access requests all fit the same pattern: anywhere people can describe what they need more easily than they can find it. Which process would you bring into Copilot chat first? Let us know in the comments.
