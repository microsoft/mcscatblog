---
layout: post
agent_edition: customer-conversation
title: "One Agent, Two Voices: Your First Agent on the Customer Conversation Harness"
date: 2026-11-29
categories: [copilot-studio, orchestration]
tags: [copilot-studio, customer-conversation, multi-agent, orchestration, voice, skills, agent-development, best-practices]
description: "What I learned building a customer care agent on the new Customer Conversation harness in Copilot Studio: when to pick it, why the Voice and Chat instruction tabs matter, how sub-agents and human handoff fit together, and what the Deploy page offers today."
author: ownoptic
image:
  path: /assets/posts/customer-conversation-harness/header.png
  alt: "Chat and voice channels feed one primary agent, which routes to three sub-agents for order status, delivery and returns. The returns sub-agent hands off to a human."
  no_bg: true
---

Your customer support has two front doors. People type into the chat bubble on your website, and people call the number on your invoices. Until now, giving both doors the same agent meant building it once and then teaching it to behave on the phone. Copilot Studio now has a harness built for exactly this job: the [Customer Conversation harness](https://learn.microsoft.com/en-us/microsoft-copilot-studio/agents-experience/overview-customer-conversation).

I built a small customer care agent on it for a fictitious store, Contoso Outdoors, and tested it in the Preview tab. This post covers when this harness is the right pick, and the handful of things I'd tell you before your first build. For a full step-by-step build, the [Customer Assist Agent lab from the Copilot & Agents Bootcamp]({% post_url 2026-11-21-copilot-agents-bootcamp %}) is the place to go. Here, I'll stick to the decisions the lab leaves to you.

> Screenshots and UI labels are from late November 2026. This harness is new and the UI moves fast; where the UI and the documentation use different words, I say so.
{: .prompt-info }

Here's the whole thing in four minutes. A customer leaving on a camping trip on Friday checks an order in web chat, then calls the same agent. On the call, the agent verifies the caller's identity, explains that the stove is backordered, swaps it for one in stock, leaves a delivery note for a neighbor, and reads back the tracking number.

> About the demo: the order is fictitious and lives in the agent's instructions, and a demo-only instruction lets the agent apply the stove swap and the delivery note itself. In a real deployment, those two changes would be tools connected to your order system. The caller is a synthetic test voice; the agent's voice is what the harness produces. The call is one continuous take, with long pauses shortened.
{: .prompt-info }

{%
  include embed/video.html
  src='/assets/posts/customer-conversation-harness/demo.mp4'
  poster='/assets/posts/customer-conversation-harness/demo-poster.jpg'
  title='Demo: the Contoso Outdoors agent in web chat and on a voice call'
  autoplay=false
%}

## When is this the right harness?

Copilot Studio offers three harnesses, and the choice comes first because it decides what you can build and how it runs. If you missed the background, [New Harness, New Rules? CAT's Got You]({% post_url 2026-07-07-new-orchestrator-resources %}) is a good primer. Here's how the three compare for a customer-facing agent, taken from [Harnesses in Copilot Studio](https://learn.microsoft.com/en-us/microsoft-copilot-studio/harnesses-overview):

| | Customer Conversation harness | Microsoft Copilot harness | Standard harness |
| --- | --- | --- | --- |
| Best for | Customer-facing, contact-center-style scenarios over voice and chat | Complex, multi-step business processes | Rule-based agents and structured conversations |
| How it works | Primary agent with specialist sub-agents, each with an escalation path | Reasons through a goal on its own, step by step | Follows the topics and rules you define |
| When things go wrong | Escalates to a human representative through a defined path | Retries and finds alternative paths | Follows the paths you built |
| Publishing | Website chat or a phone number | Internal teams or external customers | Internal teams or external customers |

So the short version: if your agent talks to customers, on a website or on the phone, and a person must be able to take over, start here. If the job is a long back-office process with files and many tools, the Microsoft Copilot harness fits better. Agents on both of these harnesses use Copilot Credits, so it's worth reading [the cost governance post]({% post_url 2026-08-07-copilot-harness-cost-governance %}) before you hand out maker access.

## One sentence in, four agents out

You'll find the harness on the Copilot Studio **Home** page under **Other ways to build**, as the **Customer conversation agent** tile.

![The Customer conversation agent tile, with a "Uses Copilot Credits" badge](/assets/posts/customer-conversation-harness/entry-point.png){: .shadow w="745" h="230" }
_The entry point, under Home > Other ways to build_

I described the agent in one sentence: a customer care agent for an online outdoor gear store that answers questions about order status, delivery times and returns over chat and phone, and hands the customer to a person when it can't resolve the issue. Copilot Studio didn't show a proposal to confirm. It went straight to the Build canvas and set up a primary agent plus three sub-agents, each with its own skill:

![Build canvas with the primary agent routing to Delivery & Shipping, Returns & Exchanges and Order Status & Tracking sub-agents](/assets/posts/customer-conversation-harness/build-canvas.png){: .shadow w="1440" h="900" }
_The generated orchestration: one primary agent that routes, three specialists that each own one kind of request_

That's a sensible first draft, and it already shows the design idea this harness is built around. Microsoft's guidance compares sub-agents to [departments in a contact center](https://learn.microsoft.com/en-us/microsoft-copilot-studio/agents-experience/sub-agents-overview-customer-conversation#best-practices-for-working-with-sub-agents): independent, mutually exclusive, each with its own tools and knowledge, so the right conversation reaches the right queue. The primary agent's orchestration reads every sub-agent's **name, description and instructions** to decide where a message goes. In practice, the description field is your routing rule. Write it so no two specialists could claim the same request.

> When two specialists need to work together, coordinate them from the primary agent's instructions, referencing each one with `/`. For example: "If a customer wants to return an item, ask /Order Status & Tracking to confirm the order first, then hand the return to /Returns & Exchanges." The primary agent can reference sub-agents; sub-agents can't reference each other.
{: .prompt-tip }

## The Voice and Chat tabs aren't optional

This is the part I'd have liked to know first. The primary agent's instructions have three tabs: **General**, **Voice** and **Chat**. (The documentation calls the second one Speech; the UI says Voice.) General applies everywhere. Voice and Chat [layer extra guidance](https://learn.microsoft.com/en-us/microsoft-copilot-studio/agents-experience/authoring-instructions-customer-conversation) on top of it for one modality. After generation, my General tab was filled in, and Voice and Chat were empty:

![Instructions panel with the General, Voice and Chat tabs, Voice selected and empty](/assets/posts/customer-conversation-harness/instruction-tabs.png){: .shadow w="720" h="160" }
_Voice and Chat start empty: "Extra guidance for phone calls, layered on top of the general instructions"_

Here's what that looked like in the Preview tab's Web Chat:

![Web Chat preview where the agent writes the order number as 4-8-2-1-3, next to the Activity map](/assets/posts/customer-conversation-harness/preview-web-chat.png){: .shadow w="1440" h="900" }
_In web chat, the agent wrote my order number as "4-8-2-1-3", the way you'd read it out on a call_

Reading an order number digit by digit is exactly right on a phone call, where "forty-eight thousand two hundred thirteen" is how mistakes happen. In a chat window it looks odd. The reason was in the generated **General** tab: under a "Voice interaction guidelines" heading, it said "Spell back critical data (names, order numbers, confirmation codes) digit-by-digit." Good advice for the phone, but General applies to every channel, so chat followed it too. When you review a generated agent, read General with that question in mind: does this line belong to one channel only?

The fix is three lines in the **Chat** tab:

```text
Write for a screen, not for the ear.
Show order numbers, dates and amounts as written values: order 48213, not 4-8-2-1-3.
Keep replies to two or three short sentences, and use a numbered list only for steps.
```

And the mirror image in the **Voice** tab, so the phone behavior stays deliberate instead of accidental:

```text
Speak in short sentences, no more than two or three per turn.
Read order numbers digit by digit and confirm them back before you act on them.
Never read out lists, links or email addresses; summarize them instead.
Spell out every number in words, never as digits: order and tracking numbers one digit at a time, like four eight two one three or C F seven seven three one two two zero eight; amounts, house numbers and dates as you would say them, like ten dollars, number twelve, or March fourteenth.
```

That last line came from listening to the calls, not from reading the transcript. With digits in the text, the voice read "4-8-2-1-3" with the dashes out loud, and when I asked for digits separated by spaces instead, the agent spaced out amounts and house numbers too ("1 0 dollars", "number 1 2"). Spelling every number out in words fixed both.

![Instructions panel with the Chat tab selected and the three chat lines filled in](/assets/posts/customer-conversation-harness/chat-tab-filled.png){: .shadow w="720" h="170" }
_The Chat tab, filled in and saved_

After saving, I started a **New test session** (context from the previous session otherwise carries over) and asked the same question. Two fresh sessions in a row, the agent wrote the order number the way a reader expects:

![Web Chat preview where the agent now writes "order 48213"](/assets/posts/customer-conversation-harness/preview-after-chat-tab.png){: .shadow w="470" h="340" }
_Same question, same agent, with the Chat tab filled in: "order 48213"_

The general rule from the [preview and test guidance](https://learn.microsoft.com/en-us/microsoft-copilot-studio/agents-experience/preview-test-customer-conversation#testing-in-voice) is blunt: if Speech behaves like your Chat channel, your channel-specific instructions aren't doing their job. Put everything that applies to both in General, and keep the two modality tabs short and specific.

## Handoff needs setup before you publish

On this harness, getting a person on the line is part of the agent itself. The documentation describes it as the [prebuilt **Escalate** tool](https://learn.microsoft.com/en-us/microsoft-copilot-studio/agents-experience/tools-prebuilt-customer-conversation). In the UI I used, it's not in the **Add tool** list. Instead, the agent panel has a **Human handoff** section whose **Handoff method** shows **Needs setup** until you choose one:

![Choose a handoff method dialog with Teams chat, Teams Phone, Email and Customer Engagement](/assets/posts/customer-conversation-harness/handoff-methods.png){: .shadow w="1440" h="900" }
_"This agent needs at least one way to hand off to a human": Teams chat, Teams Phone, Email or Customer Engagement_

Pick the method that matches where your people actually work:

- **Teams chat** notifies a person, group chat or channel in Teams. Good for a small team without a contact center.
- **Teams Phone** transfers a live call to a phone number or a Teams call queue.
- **Email** sends the conversation details to one or more recipients.
- **Customer Engagement** transfers the conversation, with its full history, to a live representative through your engagement hub.

The agent I built didn't have a method set yet. In web chat, when I asked for a person, it offered to connect me and stopped there. In an earlier voice test it was more direct: "I can't connect you to a human representative through my currently available capabilities." That's the right behavior for an unconfigured agent, and a good reminder to test the handoff path before anything else. Before you publish, also open **Review** on the **Deploy** page, which lists the issues the agent still has.

## Voice gets its own settings

Further down, the agent panel has a **Voice capabilities** section:

![Agent panel with Foundry IQ, Work IQ and Fabric IQ switches, then Voice capabilities with Biometric authentication and Voice settings](/assets/posts/customer-conversation-harness/voice-capabilities.png){: .shadow w="1440" h="900" }
_Voice capabilities: Biometric authentication and Voice settings (voice font, DTMF, sensitivity, silence, latency)_

- **Biometric authentication** is a switch here, not a tool. It verifies a caller's identity before the agent continues with sensitive requests, and it [connects to the Microsoft Contact Center Intelligence portal](https://learn.microsoft.com/en-us/microsoft-copilot-studio/agents-experience/tools-prebuilt-customer-conversation#biometric-authentication), where you configure it.
- **Voice settings** covers the voice font, DTMF (keypad tones), sensitivity, silence and latency.

One limit to design around: speech channels [don't support end-user sign-in](https://learn.microsoft.com/en-us/microsoft-copilot-studio/agents-experience/overview-customer-conversation#key-concepts), so a knowledge source that needs the customer's own credentials only works in chat. If an answer depends on who the customer is, plan how the agent identifies callers, for example with biometric authentication or a lookup tool, rather than relying on sign-in. The agent in the video uses the simplest version: before it shares anything, it asks for the caller's name, delivery address and date of birth, and only links the call to the order when all three match. That's a reasonable start for a demo; biometric authentication is the stronger check.

## Deploy starts with a demo website

The **Deploy** page combines publishing and channel setup. Before you go live, you get a **Demo website** to share with testers, then the channels:

![Deploy page with Demo website, channels Web chat and Teams Phone, and contact center tiles](/assets/posts/customer-conversation-harness/deploy-channels.png){: .shadow w="1440" h="900" }
_Deploy: a demo website, Web chat and Teams Phone today, and contact centers that require Contact Center Intelligence_

As of this writing, **Web chat** and **Teams Phone** are available, while SMS, WhatsApp, Facebook, Line and a custom app are marked **Coming soon**. The contact center tiles (Genesys Cloud CX, Dynamics 365 Contact Center, Cisco Webex, Avaya Infinity, Five9, NICE CXone, Amazon Connect, or any other) carry a **Requires Contact Center Intelligence** label. The documentation explains why: [connecting an agent to a contact center](https://learn.microsoft.com/en-us/microsoft-copilot-studio/agents-experience/build-new-agent-customer-conversation#create-from-copilot-studio-or-the-microsoft-contact-center-intelligence-portal) happens in the Microsoft Contact Center Intelligence portal, by an Omnichannel administrator. Both entry points share the same builder, so you can start in Copilot Studio and connect the contact center later.

## Key takeaways

- Pick the Customer Conversation harness when the agent talks to customers over chat or phone and a person must be able to take over.
- Treat sub-agents like departments. Their descriptions are your routing rules, so make them specific and non-overlapping.
- Fill in the **Voice** and **Chat** instruction tabs. Empty tabs let one channel's style leak into the other.
- Listen to your voice tests, don't just read them. Have the voice spell numbers out in words.
- Set up a **Handoff method** before you publish, then test the handoff first.
- Plan caller identity for voice: there's no end-user sign-in on speech channels.

Are you moving a customer-facing agent to this harness, or starting fresh? I'd like to hear how you split your sub-agents, and which handoff method your team ended up with.
