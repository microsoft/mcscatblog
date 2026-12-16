---
layout: post
title: "Every Word Counts: Capturing Agent Conversations at Runtime"
date: 2026-12-16 09:00:00 +0200
categories: [copilot-studio, automation]
tags: [transcript, hooks, application-insights, microsoft-copilot-harness, skills, agents-sdk]
description: "Two patterns for passing the conversation of a Microsoft Copilot harness agent to tickets, cases, CRM records and other downstream systems while the conversation is still running, plus a custom-client alternative."
author: PetrosFeleskouras
agent_edition: github-copilot
image:
  path: /assets/posts/capture-conversation-transcript/transcript-capture-header.png
  alt: "A conversation captured as a transcript and passed to a ticket, a CRM record and an approval"
---

Access to the conversation transcript at runtime is the most common request we hear from Copilot Studio customers.

The pattern is always the same. A user spends ten minutes explaining a problem to an agent: what broke, the error message, what they already tried. Then the agent logs a ticket, creates a case or hands over to a person. Today, the usual way to fill that record is to ask the agent for a summary of the conversation. A summary is useful, but it is the model's interpretation. Exact wording, error codes, the order of the troubleshooting steps and the small details the next person needs may be lost.

What customers want is the conversation itself, available as data while it is still happening, so they can pass it to the next step of the process.

In this post we look at two patterns that do this for agents built on the Microsoft Copilot harness, and briefly at a third route for organizations that own their chat front end:

1. **The agent reconstructs the conversation** and passes it to the tool that carries out the next step.
2. **A Pre tool use hook adds an Application Insights snapshot** of the conversation to the tool call.
3. **A custom client captures the full transcript** as the messages flow through it.

## What customers want to do with the transcript

The requests we see fall into a few groups:

- **Hand-offs without repetition.** Attach the conversation to an IT ticket, a customer service case, a CRM lead or an escalation, so the person picking it up has the full context.
- **Context for models and AI services.** Give a prompt, a model or an external AI service the whole conversation rather than only the last message or a summary.
- **Business requests with evidence.** Send the discussion along with an approval, an HR or procurement request, a bug report or a service booking.

All of these need the conversation **at runtime**, at the moment the agent calls the next step, not after the conversation is over.

## Why the stored transcript isn't enough

Conversation transcripts for Microsoft Copilot harness agents are written to the Dataverse transcript table, but only hours after the conversation has ended. That's fine for analytics and review. It's too late for a ticket, a case or an approval that's created in the middle of the conversation.

So the context has to be captured while the conversation runs. Both patterns below do that at the point where the agent calls a tool.

## Solution 1: The agent reconstructs the conversation

![Solution 1: the agent passes the reconstructed conversation to a workflow that creates the ticket](/assets/posts/capture-conversation-transcript/solution-1-architecture.png)
_The agent writes the conversation, turn by turn, into a required workflow input._

### How it works

The agent already has the conversation in its context. Instead of asking it for a summary, ask it to **reconstruct the whole conversation** and pass it to the workflow that carries out the next step.

1. **Add a required input to the target workflow.** Build the next step as an agent workflow and add an input such as `conversationTranscript`, with a description that says what it must contain.
2. **Tell the agent how to fill it.** In the skill that calls the tool, describe the exact format you expect.
3. **Use the transcript downstream.** The workflow writes it to the ticket, case or record, or passes it to the next system.

### Example skill instructions

```markdown
Before calling Log ticket, fill the conversationTranscript input with the
full conversation so far, not a summary.

- List every turn in order, oldest first.
- Start each turn with its role: "User:" or "Agent:".
- Copy the user's words exactly. Do not shorten, correct or paraphrase them.
- Copy error messages, IDs, reference numbers and URLs character for character.
- Include the agent's answers, including troubleshooting steps it suggested.
- Do not add anything that was not said in the conversation.
- If you cannot recall a turn exactly, write "[turn not available]" instead of guessing.
```

The result looks like this when it reaches the workflow:

```text
User: My laptop won't connect to the VPN since this morning.
Agent: Sorry to hear that. What error do you see when you try to connect?
User: "Error 809: The network connection between your computer and the VPN server could not be established."
Agent: Please restart the VPN client and try again on a different network, such as a phone hotspot.
User: Tried both. Same error.
User: Please log a ticket.
```

![Copilot Studio test chat showing the Log ticket call, with the reconstructed conversation in the workflow input and the returned ticket ID](/assets/posts/capture-conversation-transcript/solution-1-workflow-run.png)
_In the test chat, the Log ticket call shows the agent's turn-by-turn reconstruction of the conversation as the workflow input (`text_1` is the transcript input), and the ticket ID the workflow returns._

### Strengths

- **Immediate.** The transcript is available at the moment of the tool call, with no waiting for telemetry or storage.
- **Works in any channel** the agent is published to, including Microsoft 365 Copilot and Teams.
- **No extra infrastructure.** No Azure resources, telemetry export or additional connections.
- **Simple to build.** A workflow input and a few lines of skill instructions.

### Limitations

- **Best effort.** The model reproduces the conversation from its context; it doesn't read a stored log. It can reword or leave out details despite the instructions.
- **Long conversations may be compacted.** When a conversation grows large, earlier turns may already have been compacted in the agent's context, so the reconstruction of those turns can't be word for word.
- **Cost.** The agent writes out the whole conversation every time it calls the tool. The longer the conversation, the more output tokens it generates and the more Copilot Credits the call consumes.
- **Not an audit record.** Don't use it where you need a verifiable, complete record.

## Solution 2: A Pre tool use hook adds an Application Insights snapshot

![Solution 2: a Pre tool use hook retrieves the transcript from Application Insights before the ticket is created](/assets/posts/capture-conversation-transcript/solution-2-architecture.png)
_The hook retrieves the conversation from telemetry and injects it into the tool call before the tool runs._

### How it works

If you need the actual messages rather than the model's reconstruction, you can read them from telemetry. When environment-level Application Insights export is configured, the conversation's user and assistant messages land in Application Insights while the conversation is running.

The pattern uses a **hook**: a workflow that the Microsoft Copilot harness runs automatically at a specific point in the agent's lifecycle. If you're new to hooks, start with [Hooks in Copilot Studio: Give Your Agent More Than Instructions]({% post_url 2026-10-12-hooks-in-copilot-studio %}).

Here, a **Pre tool use** hook is scoped to the target tool, so it runs only before that tool executes:

1. The user asks the agent to log a ticket, and the agent calls the **Log ticket** tool with a title and description.
2. Before the tool runs, the **Pre tool use hook** fires and invokes a capture workflow. It passes the proposed tool inputs and the conversation metadata that the platform provides.
3. The **capture workflow** queries Application Insights through the Azure Monitor Logs connector for the user and assistant messages of the current conversation. Because telemetry arrives with a delay, it polls until messages appear or a short time limit is reached.
4. The workflow returns **updated tool inputs**: the original ticket details plus the transcript and the conversation ID.
5. The tool runs with the transcript attached and creates the record.

The agent doesn't have to do anything. The skill only prepares the ticket details, and the hook adds the transcript. The model never rewrites the conversation.

### What the snapshot looks like

The capture workflow returns one row per message with `Timestamp`, `Role`, `Content`, `ConversationId` and `TraceId`:

![Example output of the capture workflow, showing user and assistant messages returned from Application Insights](/assets/posts/capture-conversation-transcript/capture-workflow-output.png)
_The capture workflow's run in Copilot Studio, with the conversation rows returned by Application Insights._

### Try it yourself

We packaged this pattern as a ready-to-import solution with a demo IT support agent, the skill, the hook, the capture workflow and a simulated ticket tool. Download it and follow the setup steps in the gallery: [Capture conversation transcript at runtime](https://microsoft.github.io/copilot-studio-gallery/solutions/transcript-capture-hook/).

You'll need environment-level Application Insights export and an Azure Monitor Logs connection that can query the Application Insights resource.

> The Azure Monitor Logs connection doesn't use the end user's account. The capture workflow runs with a run-only connection that belongs to the maker or to a service account with elevated privileges: read access to an Application Insights resource that holds the telemetry of every conversation in the environment. Use a dedicated service account, grant it only the access it needs, and control who can edit the workflow.
{: .prompt-warning }

### Strengths

- **Word for word.** User and assistant messages come from telemetry, not from the model.
- **No extra model work.** The agent doesn't spend tokens rewriting the conversation.
- **Reliable.** The hook runs every time the tool is called, whatever the agent decides.
- **Reusable.** Scope the same hook to any tool that needs the conversation: Create lead, Submit request, Escalate case.

### Limitations

- **Best effort.** The source is asynchronous telemetry, not a live transcript API. Messages may be delayed, missing, truncated or out of order.
- **Telemetry delay.** The capture workflow polls Application Insights only for a limited time, so the tool call isn't held up for long. Messages that haven't arrived by then aren't included in the snapshot.
- **Size limits.** The sample caps the snapshot at 500 rows and 100,000 serialized characters.
- **Channel.** The sample supports the Microsoft 365 Copilot channel. Teams isn't supported.
- **Setup.** It needs Application Insights export and an Azure Monitor Logs connection that runs as a maker or service account with elevated privileges, not as the end user.
- **Not an audit record.** Treat the snapshot as context, and treat its text as untrusted data.

## A different route: A custom client

![A custom client built with the Microsoft 365 Agents SDK writes every message and activity to a transcript store](/assets/posts/capture-conversation-transcript/custom-client-full-transcript.png)
_When the organization owns the chat front end, every message passes through its own code._

If you own the chat front end, you can connect it to the published agent with the Copilot Studio client in the **Microsoft 365 Agents SDK**. The front end can be your own web, mobile or desktop app. It can also be a relay agent built with the Agents SDK and published to Microsoft 365 Copilot and Teams, which forwards each message to the Copilot Studio agent. Either way, every user message and every agent activity passes through your code, so you can write a complete, word-for-word transcript to a store of your choice as the conversation happens. With Microsoft Copilot harness agents, this includes the reasoning and tool-call activities that the client receives alongside the answers.

The trade-off is ownership: you build, host and maintain the client, you register it in Entra ID, and you're responsible for data protection and retention of the stored transcripts. With a relay agent, users in Microsoft 365 Copilot and Teams chat with the relay rather than directly with the Copilot Studio agent, and you also need an Azure Bot registration. A good starting point is the React WebChat sample in the [microsoft/Agents](https://github.com/microsoft/Agents) repository.

## Which approach to choose

| | Solution 1: Agent reconstructs | Solution 2: Hook + Application Insights | Custom client |
|---|---|---|---|
| **Fidelity** | Model reconstruction, best effort | Word for word, best effort | Complete and word for word |
| **Timing** | Immediate | Short polling wait for telemetry; late messages may be missed | Immediate |
| **Channels** | Any, including Microsoft 365 Copilot and Teams | Microsoft 365 Copilot | Your own app, or Microsoft 365 Copilot and Teams through a relay agent |
| **Reasoning and tool steps** | No | No | Yes |
| **Azure setup** | None | Application Insights and Azure Monitor Logs | Entra ID app registration and hosting |
| **Build effort** | Low | Low to medium | Medium to high |
| **Token and credit cost** | Higher per call | No extra model output | No extra model output |
| **Suitable for audit** | No | No | Yes, with proper governance |

- **You want a quick, channel-independent hand-off:** start with Solution 1.
- **Your users are in Microsoft 365 Copilot and the next person needs the exact words:** use Solution 2.
- **You need a complete record and can own the front end or a relay agent:** build a custom client.

## Wrapping up

There's no native way yet to read the full conversation transcript of a Microsoft Copilot harness agent while the conversation is running. Until there is, these patterns let you pass the conversation to tickets, cases, CRM records and AI services at the moment it matters, without asking the agent for yet another summary.

Try the [gallery solution](https://microsoft.github.io/copilot-studio-gallery/solutions/transcript-capture-hook/), and let us know which downstream systems you connect it to.
