---
layout: post
agent_edition: github-copilot
title: "Inside Copilot Studio MCP: From a Prompt to an Agent and a Workflow"
date: 2027-01-15
categories: [copilot-studio, workflows]
tags: [copilot-studio, mcp, model-context-protocol, github-copilot, workflows]
description: "Use GitHub Copilot CLI or VS Code with Copilot Studio MCP to discover capabilities, review definitions, and save an agent and a standalone workflow as drafts."
author: jpad5
image:
  path: /assets/posts/copilot-studio-mcp-prompt-to-agent-workflow/images/header.png
  alt: "An orange cat uses a developer terminal connected through an approval checkpoint to an AI agent and a branching workflow."
---

You've described an agent to your coding assistant, and it's produced a convincing definition. But where does that definition go? Is it a local proposal, a saved Copilot Studio draft, or something users can actually run?

The **Microsoft Copilot Studio MCP server** brings discovery, authoring, and management into GitHub Copilot CLI or VS Code agent mode. In this walkthrough, we'll use it to create two separate drafts: an agent that explains a synthetic expense-routing rule, and a standalone workflow that expresses the rule as deterministic control flow. You'll see what Copilot writes, what the service saves, and where each walkthrough stops.

This is **Part 1 of 2**. Part 2 will examine a local-files-first development lifecycle with MSAgent CLI.

> The demonstrations below reached one approved draft save for each artifact. Neither artifact was published or behavior-tested, and the workflow wasn't enabled or run. Product documentation was checked on December 16, 2026; capability screenshots reflect the recorded connection, not a guarantee of availability in every environment.
{: .prompt-info }

## What the MCP server does

Model Context Protocol (MCP) gives an AI client a standard way to discover tools and their input contracts. Here, GitHub Copilot is the client, and Copilot Studio is the platform being managed.

The [documented connection](https://learn.microsoft.com/microsoft-copilot-studio/agents-experience/copilot-studio-mcp) uses the Microsoft-published `@microsoft/copilot-studio-mcp` npm package. Your client launches it with `npx` and communicates over standard input/output (stdio). After browser sign-in and environment selection, the server connects to the Copilot Studio service. There's no source repository to clone just to use the server, and you don't need a remote MCP URL.

Three responsibilities stay separate:

- **Copilot interprets the request and authors the definition.** It reads the platform guidance and schemas, then supplies a complete definition.
- **The MCP server exposes the service contract.** Its management tools validate and save definitions supplied by the client.
- **You choose the target and approve changes.** Registering the server doesn't grant environment access or authorize publication, execution, or connector access.

The diagram below shows those roles from prompt to service:

![GitHub Copilot authors definitions, the Copilot Studio MCP server exposes service operations, and the maker selects the environment and approves changes.](/assets/posts/copilot-studio-mcp-prompt-to-agent-workflow/images/01-mcp-architecture.svg)
_Copilot authors, the MCP server exposes the service contract, and you approve consequential changes._

This connection also differs from [adding an MCP server as an agent tool]({% post_url 2026-04-10-hello-world-mcp-copilot-studio %}) or [calling a published agent through its MCP channel]({% post_url 2026-11-12-call-ghcp-harness-agents-mcp-a2a %}). Here, MCP is the authoring and management connection.

### The tools behind the conversation

Microsoft documents five core service tools:

| Tool | What it contributes |
|---|---|
| `get_copilot_studio_skills` | Task-specific guidance and the corresponding `schema.json`, read before authoring |
| `discover_resources` | Focused action contracts, connector-operation schemas, connections, and attachable resources |
| `manage_agents` | Agent inventory, draft authoring, lifecycle operations, previews, and evaluations |
| `manage_workflows` | Workflow inventory, draft authoring, lifecycle operations, tests, and run diagnostics |
| `get_consumption` | Historical usage and current environment capacity information |
{: #copilot-mcp-tools }

<style>
  .content table#copilot-mcp-tools {
    width: 100%;
    table-layout: fixed;
  }
  .content .table-wrapper > table#copilot-mcp-tools th,
  .content .table-wrapper > table#copilot-mcp-tools td,
  .content table#copilot-mcp-tools code {
    white-space: normal;
    overflow-wrap: anywhere;
  }
  .content table#copilot-mcp-tools th:first-child {
    width: 35%;
  }
</style>

Availability depends on rollout, permissions, environment, and client policy. Before constructing unfamiliar arguments, Copilot can use `discover_resources` with `action=describe_actions` to read the selected action's inputs and side-effect metadata. Discovering an action doesn't authorize running it.

## Connect and inspect the available capabilities

You'll need a Microsoft work account with the required Copilot Studio entitlement and environment access, an MCP-compatible client, compatible Node.js/npm/npx where the server runs, and organizational approval. Follow [Configure access to Copilot Studio MCP](https://learn.microsoft.com/microsoft-copilot-studio/agents-experience/copilot-studio-mcp-configure) for the current prerequisites and sign-in process. Additional connectors need their own authorization; these demos don't use any.

For GitHub Copilot CLI, the [documented registration command](https://learn.microsoft.com/microsoft-copilot-studio/agents-experience/copilot-studio-mcp-vscode-copilot-cli#add-the-server-from-the-terminal) is:

```powershell
copilot mcp add copilot-studio-mcp -- npx -y @microsoft/copilot-studio-mcp@latest
```

Review the package and your organization's policy before running it. The command changes CLI configuration and lets `npx` retrieve and launch the package. For repeatable demos, record the resolved version or use an approved pinned version.

In VS Code, use the [registry listing or documented configuration](https://learn.microsoft.com/microsoft-copilot-studio/agents-experience/copilot-studio-mcp-vscode-copilot-cli#visual-studio-code), enable the tools in an agent-capable chat, and review the trust prompt. GitHub Copilot CLI doesn't read the VS Code-specific `.vscode\mcp.json` file.

Start with this discovery prompt:

```text
Use Copilot Studio MCP if available. If absent, explain the documented setup
and stop; do not install or register software.

Check connection status. Reuse an already-ready connection, but confirm its
target. List environments through supported connection tools and ask me to
choose a nonproduction target. Never request credentials or consent codes.

After selection, show the returned agent/workflow management capabilities,
authoring guidance and schema availability, built-in trigger/action support,
and usage/capacity inspection capabilities. Read focused action contracts
before constructing unfamiliar arguments.

Distinguish read-only metadata inspection, no-save validation, cloud writes,
and operations that execute or can have external effects. Do not create,
edit, publish, activate, test, run, repair, or delete anything.
Report missing capabilities instead of substituting another product.
Keep account details and environment identifiers out of public captures.
```

The important result is a confirmed environment and a current capability list. Connection status, guidance, schemas, and inventories are inspection steps. No-save validation checks a supplied definition. Saving changes cloud state, while previews and tests can execute real work. Keep browser sign-in and consent in the supported interactive experience, not in chat.

## Use a prompt to create an agent

The first example is an **Expense Routing Guide**. It explains a supplied rule, but can't approve expenses, send messages, or call a business system. That keeps the focus on authoring and saving rather than enterprise data access.

This walkthrough targets an agent powered by the **Microsoft Copilot harness**, formerly called the GitHub Copilot harness. Recorded capability output can still use the older name. It uses the native MCP definition route.

Before authoring, ask `list agent capabilities`. In the recorded connection, the response included draft creation, updates, no-save validation, publication, channels, sharing, testing, evaluations, and conversation inspection:

![Copilot CLI lists agent capabilities, including discovery, draft authoring, lifecycle operations, channels, sharing, testing, and evaluations.](/assets/posts/copilot-studio-mcp-prompt-to-agent-workflow/images/agent-capabilities.png){: .shadow }
_Agent capabilities returned by the recorded connection. The screenshot uses the earlier GitHub Copilot harness name._

The prompt below uses discovery, no-save validation where supported, and one approved draft save. It leaves publication, sharing, channels, and testing out of scope.

### The agent creation prompt

```text
Using the confirmed nonproduction environment and supported Copilot Studio
MCP agent-definition tools, propose an agent named "Expense Routing Guide".
If an agent with that name already exists, ask before creating another.

It explains this synthetic demonstration rule:
- Compare amount_cents with threshold_cents.
- Strictly greater means review_required.
- Equal or lower means within_demo_threshold.
- Explain the distinction; never describe either result as payment approval.

Use only this supplied rule. Do not add knowledge sources, connectors,
external tools, channels, or workflow bindings. Ask for missing inputs.
For negative, fractional, or nonnumeric inputs, explain that the demo accepts
only nonnegative integer cents and request corrected values.
Do not claim that conversational instructions enforce a typed input schema.

Read current agent-authoring guidance and schema.json. Discover supported
models and agent settings instead of guessing identifiers.
Show the instructions, model choice, limitations, and proposed definition.
Perform no-save validation if supported, then ask for approval to save
exactly one draft. Do not publish, share, enable channels, or test it.
If the save result is uncertain, inspect known state before retrying.
```

### Watch the draft save

The recording follows the same task and approval boundary. Copilot confirms the Sandbox target, reads the guidance, schema, and models, passes no-save validation, and saves one draft after approval. Copilot Studio then lists **Expense Routing Guide** as a draft. The prompt above adds an explicit duplicate-name check for readers repeating the exercise.

<video controls preload="metadata" width="100%" poster="{{ '/assets/posts/copilot-studio-mcp-prompt-to-agent-workflow/images/agent-demo-poster.png' | relative_url }}" aria-describedby="agent-demo-desc">
  <source src="{{ '/assets/posts/copilot-studio-mcp-prompt-to-agent-workflow/recordings/CopilotMCP-Agent-Demo-v1.mp4' | relative_url }}" type="video/mp4">
  <a href="{{ '/assets/posts/copilot-studio-mcp-prompt-to-agent-workflow/recordings/CopilotMCP-Agent-Demo-v1.mp4' | relative_url }}">Download the agent creation demo</a>
</video>
<p id="agent-demo-desc"><em>Video 1 - Discovery, proposal, no-save validation, and one approved draft save. Nothing is published, shared, or tested.</em></p>

The broader lifecycle continues beyond that save. The diagram separates inspection and proposal from a cloud write, execution, and release:

![Agent lifecycle: discover, propose, validate, save a draft, exercise behavior, release, and maintain. Saving, execution, and release have separate approval boundaries.](/assets/posts/copilot-studio-mcp-prompt-to-agent-workflow/images/02-agent-lifecycle.svg)
_The recording completes steps 1 to 4. Behavior testing and release remain later decisions._

## Use a prompt to create a workflow

The second example expresses the same rule as deterministic control flow, with amount validation and a category-based review queue. It creates a **separate, standalone workflow**; it doesn't connect the workflow to the agent.

Here, **workflow** means the newer Copilot Studio experience powered by the Microsoft Copilot harness. Classic agent flows and Power Automate cloud flows are different targets. This exercise creates a new native workflow rather than converting either format; check the current [workflow FAQ](https://learn.microsoft.com/microsoft-copilot-studio/workflows-experience/faq-workflows) for migration support.

Ask `list workflow capabilities` before authoring. The recorded connection returned draft creation and updates, no-save validation, publication and enablement, testing, run diagnostics, and node evaluations:

![Copilot CLI lists workflow capabilities, including discovery, draft authoring, publication, enablement, sharing, testing, run diagnostics, and node evaluations.](/assets/posts/copilot-studio-mcp-prompt-to-agent-workflow/images/workflow-capabilities.png){: .shadow }
_Workflow capabilities returned by the recorded connection._

The current MCP `workflow-authoring` guidance says that `manage_workflows` with `action=publish` publishes the saved draft **and requests enablement**. Publication and enabled state are separate outcomes, but publishing isn't necessarily an inactive staging step. Read the current action contract before approving publication, then inspect the result and read back the workflow summary to confirm its actual state.

### The workflow creation prompt

```text
Create a standalone Copilot Studio workflow called "Expense Routing
Workflow" in the environment we confirmed. It's a demo that routes
synthetic expenses, so use made-up numbers only and no connectors.
If a workflow with that name already exists, ask me before making
another one.

Someone starts it manually and enters three things: an amount in cents,
a threshold in cents, and a category such as travel, software, or office.

First, check that both amounts are whole numbers of zero or more. If
either isn't, produce "invalid_input; queue: none" and stop that path.

For valid input, pick a review queue from the category: travel goes to
travel_review, software goes to it_review, and anything else goes to
general_review. Ignore capitalization.

Then compare the amounts. Only when the amount is strictly greater than
the threshold, produce "review_required; queue: <chosen queue>".
Otherwise, including when they are equal, produce
"within_demo_threshold; queue: none". These are labels, not approvals.

Copilot Studio MCP rules for this run:
- Read the workflow-design and workflow-authoring guidance and
  schema.json first, and build only from the built-in actions they
  describe. If something I asked for isn't supported, stop and tell me.
- Initialize the review-queue variable once, at the top level of the
  workflow, before any condition; only set its value inside branches.
- Make every Compose input a single text string, not an object.
- End the invalid-input path with that Compose, not Terminate.
- Show me the graph, the expressions, and the full definition, and say
  which input checks the trigger can and can't enforce on its own.
- Run no-save validation, then ask before saving exactly one draft.
- Don't publish, enable, test, or run it. If a save result is uncertain,
  inspect known state before retrying.
```

### Inspect the recorded definition

[Download the approved workflow JSON]({{ '/assets/posts/copilot-studio-mcp-prompt-to-agent-workflow/downloads/expense-routing-workflow.json' | relative_url }}). This is the complete create-parameters object from the December 15, 2026 recording session. That session records a successful draft save and an independent readback matching the approved definition. The file contains no environment, workflow, or connection identifiers. Review it against your connection's current guidance and schema before proposing a save.

The manual trigger requires `amount_cents` and `threshold_cents` as JSON `number` values and `category` as a `string`. It doesn't declare a minimum or an integer-only constraint. The `Validate_Amounts` condition checks each amount with `greaterOrEquals(value, 0)` and `mod(value, 1) == 0`. Negative or fractional numbers take the invalid-input branch; missing or incorrectly typed inputs may be rejected before that branch. These are the intended paths in the saved definition, not observed runtime results.

The valid branch uses `@toLower(triggerBody()?['category'])` for category matching, then compares the original amounts with strict `greater`. It ignores case, not surrounding whitespace. Inputs remain subject to the platform's numeric precision and supported ranges.

All result labels are **Compose outputs**, not HTTP responses or responses to an agent.

### Constraints encountered during preparation

The final block of the prompt reflects the preparation notes for this demo:

- **Variable placement:** initialize the review-queue variable at the top level, then set it inside branches.
- **Invalid-input branch:** no-save validation rejected a nested `Terminate` action with `WORKFLOW_CONTROL_REVIEW`: "The action is nested under a control-flow container; automatic conversion would risk changing execution order."
- **Compose inputs:** the preparation notes report the designer message "Inputs must be string" for object-valued Compose inputs, although MCP validation had accepted them.

The [sanitized recording evidence]({{ '/assets/posts/copilot-studio-mcp-prompt-to-agent-workflow/downloads/recording-evidence.json' | relative_url }}) separates the session's validation and readback results from preparation-note observations. The resolved MCP package version and a separate raw designer diagnostic for the Compose message weren't recorded in the available source materials. Treat these as dated observations rather than version-specific guarantees. Passing no-save validation didn't establish publication compatibility or runtime behavior.

### Watch the draft save

In the workflow recording, Copilot checks for an existing workflow, reads the guidance and schema, shows the definition, passes no-save validation, and saves one approved draft. The designer then shows **Expense Routing Workflow** with validation, switch, and threshold branches.

<video controls preload="metadata" width="100%" poster="{{ '/assets/posts/copilot-studio-mcp-prompt-to-agent-workflow/images/workflow-demo-poster.png' | relative_url }}" aria-describedby="workflow-demo-desc">
  <source src="{{ '/assets/posts/copilot-studio-mcp-prompt-to-agent-workflow/recordings/CopilotMCP-Workflow-demo-2.mp4' | relative_url }}" type="video/mp4">
  <a href="{{ '/assets/posts/copilot-studio-mcp-prompt-to-agent-workflow/recordings/CopilotMCP-Workflow-demo-2.mp4' | relative_url }}">Download the workflow creation demo</a>
</video>
<p id="workflow-demo-desc"><em>Video 2 - Authoring, no-save validation, and one approved workflow draft save. Nothing is published, enabled, tested, or run.</em></p>

You can inspect the resulting graph without starting a test:

![The Expense Routing Workflow designer shows a draft with a top-level review-queue variable, amount validation, category branches, and a threshold comparison.](/assets/posts/copilot-studio-mcp-prompt-to-agent-workflow/images/workflow-demo-poster.png){: .shadow }
_The saved draft in the designer. A visible graph confirms the authoring result, not the routing behavior._

The workflow lifecycle has its own release and execution steps:

![Workflow lifecycle: discover and design, author and validate, save a draft, inspect the graph, publish and enable, run approved cases, and inspect results.](/assets/posts/copilot-studio-mcp-prompt-to-agent-workflow/images/04-workflow-lifecycle.svg)
_The recording reaches draft save and graph inspection, steps 1 to 4. Release and execution remain outstanding._

> In the [workflow designer](https://learn.microsoft.com/microsoft-copilot-studio/workflows-experience/flow-designer#test-the-whole-workflow), whole-workflow **Test** can save and publish before running, and can install new connections on first run. Node testing doesn't publish, but it can invoke a real connector API. Read the selected MCP action's contract rather than assuming it behaves exactly like the designer.
{: .prompt-warning }

## Before you continue

For a later approved behavior check, include below-threshold, equality, above-threshold, missing-input, and invalid-input cases for both artifacts, plus mixed-case categories for the workflow. Compare the reached steps and actual outputs with the expected labels; an overall **Succeeded** status alone doesn't establish correct routing.

For agent investigations after execution, [Inside Microsoft Copilot Harness Transcripts]({% post_url 2026-08-23-reading-github-copilot-harness-transcripts %}) explains how available conversation traces help you follow tool calls and turn lifecycles.

## Next: local source with MSAgent CLI

Part 2 will examine the [preview MSAgent CLI](https://learn.microsoft.com/copilot/managed-runtime/developer/agents/cli/). Its `Microsoft.Agents.Hosting.Cli` package installs the `msagent` command for working with local definitions, source control, and cloud deployment. It's a different tool from GitHub Copilot CLI, although a coding assistant can help operate it.

What would you want to inspect before approving your first agent or workflow draft?
