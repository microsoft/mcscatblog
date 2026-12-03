---
layout: post
title: "Connecting Cowork to Multiple Dataverse Environments with Native Tools"
date: 2026-12-03
categories: [copilot-studio, dataverse]
tags: [copilot-studio, microsoft-365-copilot, cowork, dataverse, plugins, connectors]
description: "Copilot Cowork can read from several Dataverse environments out of the box. To write to more than one in the same session, add a single agentConnectors entry to your plugin manifest."
author: giorgioughini
agent_edition: both
image:
  path: /assets/posts/cowork-multiple-dataverse/header.png
  alt: Copilot Cowork and Copilot Studio icons with an arrow pointing to the Dataverse logo
---

Sooner or later, someone asks Cowork to do something like this: "Find this account in production, check whether the same one exists in the sandbox, and fix the phone number in both." Reasonable request. Real Dataverse estates are rarely a single environment, and the people who live in them (consultants, admins, anyone with a dev/test/prod split) switch between orgs all day.

Good news first: Cowork can read Dataverse by default, including across multiple orgs. No setup required, so the "look it up in both places" half of that request already works.

Writing is where it gets interesting.

## The trivial route: the Dataverse plugin

The obvious way to give Cowork write access is to open **Customize → Plugins** and enable the Microsoft Dataverse plugin.

![The Microsoft Dataverse plugin in Cowork with its connection shown as connected](/assets/posts/cowork-multiple-dataverse/dataverse-plugin.png){: .shadow }
_The Microsoft Dataverse plugin, connected to a single environment_

It works, and for a single environment it's all you need. The catch is in the **Connections** section: the plugin signs you in to **one** Dataverse instance. Want to write to a second org in the same session? You'd be disconnecting and reconnecting, which is not the workflow anyone had in mind.

## The fix: bring the connector in through your own plugin

If your task needs to write to several instances during the same session, build a plugin for that task and declare the Dataverse connector in its `manifest.json`:

```json
"agentConnectors": [
  { "id": "shared_dataverse", "displayName": "Dataverse (multi-org)" }
]
```

Here's where it sits in a real manifest, a plugin that routes product feedback, with the new property right after the skills:

![A plugin manifest.json with the agentConnectors property highlighted](/assets/posts/cowork-multiple-dataverse/manifest-agent-connectors.png){: .shadow }
_The `agentConnectors` entry, next to the plugin's `agentSkills`_

That's the entire change. The plugin's own skills and instructions stay exactly as you wrote them.

## What this unlocks

Declaring the connector this way gives Cowork access to its **native Dataverse write tools**. They live outside your plugin, so you don't have to implement or host anything to get them, and they aren't tied to a single environment. Your plugin supplies the task logic (which orgs, which records, what to ask for approval on), and Cowork's native tools do the reading and writing.

In practice, the "fix this account in prod and sandbox" scenario becomes one session: Cowork reads both environments, shows you what it intends to change, and writes to each org you've pointed it at.

> Using Dataverse into `agentConnectors` is a recent capability that's not fully documented yet. Treat the property as current behavior as of December 2026, test it, and recheck the documentation it if your plugin stops picking up the connector.
{: .prompt-warning }

## Takeaways

- Reading Dataverse from Cowork works out of the box, across multiple orgs.
- The Dataverse plugin under **Customize → Plugins** is the quick way to write, but it's tied to one environment.
- For multi-org writes, ship a task-specific plugin and add `agentConnectors` with `shared_dataverse` to its manifest.
- The write tools are Cowork's native ones, separate from your plugin, so there's nothing extra to build.

If you're already watching what Cowork consumes while it works across environments, the [credit consumption analysis]({% post_url 2026-11-20-copilot-cowork-credit-analysis %}) shows how to dig into that data.
