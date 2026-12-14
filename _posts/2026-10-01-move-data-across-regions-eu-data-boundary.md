---
agent_edition: both
layout: post
title: "\"Move Data Across Regions\" Doesn't Mean What You Think (If You're in the EU Data Boundary)"
date: 2026-10-01
categories: [copilot-studio, governance]
tags: [eu-data-boundary, data-residency, flex-routing, power-platform-admin-center, generative-ai-settings, compliance, models]
description: "For EU Data Boundary environments, the 'Move data across regions' setting can allow Azure OpenAI processing in other boundary locations. Learn how it differs from flex routing and why model-specific availability matters."
author: martinrinas
image:
  path: /assets/posts/move-data-across-regions-eu-data-boundary/header.png
  alt: "A cat examines displays labeled In-country / Region, Within EU Data Boundary, and Rest of World"
  no_bg: true
published: true
---

I keep having the same conversation with European customers. It usually goes something like this:

> "We'd love to use the latest model in Copilot Studio, but it isn't showing up for us."
> "Have you enabled *Move data across regions* on the environment?"
> "Absolutely not. Our data has to stay inside the EU Data Boundary."

Totally fair instinct. The label sounds scary. If you're a compliance or security lead, a checkbox called *Move data across regions* reads a lot like *Send my data somewhere I promised it wouldn't go*.

Here's the point: **for Azure OpenAI processing** described in Microsoft's regional table, enabling *Move data across regions* allows processing **in other EU Data Boundary locations** for an in-scope Copilot Studio tenant (billing address in the EU or EFTA, with all environments in regions inside the boundary; see Microsoft's [EU Data Boundary guidance](https://learn.microsoft.com/microsoft-copilot-studio/geo-data-residency)). That doesn't establish where every Copilot Studio model processes data. Model behavior can vary, and some models may process outside the environment's region even when cross-geo movement is restricted. Check the selected model's [Microsoft Copilot harness](https://learn.microsoft.com/microsoft-copilot-studio/agents-experience/authoring-agent-model-availability) or [Standard harness](https://learn.microsoft.com/microsoft-copilot-studio/authoring-select-agent-model) availability guidance.
**Flex routing** is a separate setting that controls LLM inferencing outside the boundary during peak demand.

Let's untangle the two.

## What the setting actually controls

Copilots, agents and generative AI features in Power Platform and Dynamics 365 depend on large language model (LLM) capacity that isn't deployed in every single country or region. The [Move data across regions](https://learn.microsoft.com/power-platform/admin/geographical-availability-copilot) article on Microsoft Learn puts it plainly: even where there's some in-region capacity, data may still need to move for availability reasons or because a feature depends on other capacity or services.

For the Azure OpenAI service covered by the table, when you turn *Move data across regions* on, your prompts and responses **may** be processed in the location listed for your region. The key part is **where** that location is. For European environments, the documented processing location is:

| Where your environment is hosted | Where Azure OpenAI processing happens when the setting is on |
|---|---|
| Europe | In the EU Data Boundary |
| France, Germany, Norway, Sweden, Switzerland | In the EU Data Boundary |
| United Kingdom | In region, or in the EU Data Boundary |

*Source: [Move data across regions for Copilots, AI agents, and generative AI features](https://learn.microsoft.com/power-platform/admin/geographical-availability-copilot), as of October 2026. Always check the live table, it changes as capacity grows.*

The docs also call out that if your environment is hosted in the EU Data Boundary, an Azure OpenAI endpoint **in the same boundary** is used.

For a German environment, the table says that turning the setting on may allow Azure OpenAI processing in other EU Data Boundary locations, not just Germany. That table doesn't establish the processing location for every Copilot Studio model; check the selected model's regional guidance.

For the documented Azure OpenAI path, a few more facts from the docs may help:

- Cross-region processing only happens when the required model isn't deployed locally, when local capacity is maxed out, or when there's a reliability issue with the local model.
- Microsoft doesn't log, store or retain the input or output data during this process. There's no persistence.
- For Core Online Services, the setting doesn't change the Product Terms commitments about where Customer Data is stored at rest.

## What happens if you leave it off

This is the part people usually don't expect. Turning the setting off doesn't disable Copilot Studio or every generative AI feature. For the Azure OpenAI behavior described by the regional table, it can limit processing to capacity in the environment's region, so some models and features may be unavailable. **Don't treat that as a guarantee for every Copilot Studio model:** Microsoft's model availability guidance identifies models whose processing can differ from this setting.

I saw a version of this with a UK customer earlier this year. Their environment was in the UK with the setting off, and they couldn't use a newly released model they wanted. Their requirement was to keep processing within the EU Data Boundary, not strictly within the UK. For the Azure OpenAI path, turning the setting on also allowed processing in other EU Data Boundary locations. It unlocked the model in this case, but model availability and processing behavior depend on the selected model.

That's the pattern I see over and over: the setting is off because of a requirement it may not affect, and the environment can end up with a reduced feature set.

## Flex routing: the setting that does cross the boundary

If your environment is in the EU Data Boundary, the same *Generative AI features* pane shows an extra checkbox: **Allow flex routing during periods of peak load**.

Flex routing allows LLM inferencing, and storage of associated pseudonymized data, to happen **outside** the EU Data Boundary during periods of peak demand. Microsoft's guidance says that clearing it keeps LLM inferencing inside the boundary, even at peak. This is a control for LLM inferencing, not a blanket guarantee that no data of any kind is transferred outside the boundary; Microsoft documents [limited and feature-specific transfers](https://learn.microsoft.com/privacy/eudb/eu-data-boundary-ongoing-partial-transfers).

A few details worth knowing:

- Flex routing is only available when *Move data across regions* is on. If the flex routing checkbox is visible but greyed out, either it's turned off in the Microsoft 365 admin center or *Move data across regions* isn't enabled.
- For tenants managed through the Microsoft 365 admin center, the Power Platform setting follows the Microsoft 365 admin center toggle unless *Move data across regions* is turned off.
- **Flex routing is on by default for eligible tenants created after March 25, 2026.** For eligible tenants that existed on or before that date, check the tenant setting in the [Microsoft 365 admin center](https://learn.microsoft.com/copilot/manage/copilot-flex-routing#configure-flex-routing). The documented path is **Copilot** > **Settings** > **View all** > **Flex routing during peak load periods**.
- Wherever inferencing happens, data is encrypted in transit and at rest. Data at rest stays in the EU Data Boundary, except limited pseudonymized data stored outside for security and operational purposes.

> If your requirement is that **LLM inferencing stays inside the EU Data Boundary during peak demand**, disable flex routing and verify the applicable tenant and environment settings. This control doesn't guarantee that no data of any kind leaves the boundary. Check the selected model's processing guidance and review Microsoft's documented [limited and feature-specific transfers](https://learn.microsoft.com/privacy/eudb/eu-data-boundary-ongoing-partial-transfers).
{: .prompt-warning }

## Choose the settings in two steps

These settings answer two different questions. Decide how far processing can move during normal operation first, then decide what can happen during peak demand.

### 1. Choose whether data can move across regions

For Azure OpenAI processing in an environment in the EU Data Boundary or the UK:

| Azure OpenAI processing requirement | Move data across regions |
|---|---|
| Must stay in the environment's country or region | **Off** |
| Can use other listed locations within the EU Data Boundary | **On** |

For the documented Azure OpenAI behavior, **off** restricts processing to the environment's region; **on** can also use the other locations listed in the Learn table. For UK environments, that table lists in-region or EU Data Boundary processing. These statements don't apply to every Copilot Studio model: check the selected model's [Microsoft Copilot harness](https://learn.microsoft.com/microsoft-copilot-studio/agents-experience/authoring-agent-model-availability) or [Standard harness](https://learn.microsoft.com/microsoft-copilot-studio/authoring-select-agent-model) availability guidance.

For environments elsewhere, check the [region table in the Learn article](https://learn.microsoft.com/power-platform/admin/geographical-availability-copilot) for the applicable processing locations.

### 2. For eligible EU Data Boundary environments, choose what happens at peak

| Peak-demand requirement | Allow flex routing |
|---|---|
| LLM inferencing must stay within the EU Data Boundary | **Off** |
| LLM inferencing can temporarily leave the EU Data Boundary | **On** |

If you turn flex routing off, check the setting in both the Power Platform admin center and the Microsoft 365 admin center.

## Watch out for the other checkboxes

The *Generative AI features* pane has a couple more options that depend on *Move data across regions* being on. They're not the same thing, so read them separately:

- **Bing search.** Lets agents use Bing's APIs to improve answers from your data sources. The table in the docs lists **United States** as the location where data is stored and processed for Bing Search, for every region, including Europe. If that's a problem for your use case, leave Bing search off. Turning on *Move data across regions* doesn't force you to turn it on.
- **Microsoft 365 services.** Enables features powered by Microsoft 365 services, which store data according to Microsoft 365 terms and data residency commitments.

> Rule of thumb: *Move data across regions* is the prerequisite, not the decision. Each checkbox after it is its own decision.
{: .prompt-tip }

### Where to find it

1. Sign in to the [Power Platform admin center](https://admin.powerplatform.microsoft.com).
2. Go to **Manage** > **Environments** and select your environment.
3. On the **Generative AI features** card, select **Edit**.
4. Review the terms and set **Move data across regions**, **Bing search**, **Microsoft 365 services** and **Allow flex routing during periods of peak load** as needed.
5. Select **Save**.


![Generative AI features pane in the Power Platform admin center](/assets/posts/move-data-across-regions-eu-data-boundary/genai-features-pane.png){: .shadow w="696" h="610" }
_Generative AI features setting_

Managing many environments? You can set this at scale with the [**Generative AI settings** environment rule](https://learn.microsoft.com/power-platform/admin/environment-groups-rules), instead of clicking through each environment. For another example of environment-level governance, see [Copilot Studio Kit]({% post_url 2026-03-06-copilot-studio-kit %}).

For a separate example of an environment-level admin control, see [Authentication for agents]({% post_url 2026-06-14-agent-authentication-controls %}).


## Key takeaways

- For the documented Azure OpenAI path in an EU Data Boundary environment, *Move data across regions* can allow processing in other locations inside that boundary. Don't treat this as a guarantee for every Copilot Studio model; check the selected model's availability guidance.
- **Flex routing** is the setting that lets LLM inferencing leave the EU Data Boundary at peak load. Turn it off if that's your requirement, and check the default, since it's on for eligible tenants created after March 25, 2026.
- Leaving *Move data across regions* off can limit Azure OpenAI processing to capacity in the environment's region, but it isn't a universal guarantee of in-region processing for every Copilot Studio model.
- **Bing search** is processed in the United States per the docs. Decide on it separately.
- The EU Data Boundary includes EU and EFTA countries; an EU-only requirement is narrower.
- The flex-routing control is about LLM inferencing, not every data flow. Review documented exceptions separately.
- For Azure OpenAI, UK environments are a special case: the table lists in-region or EU Data Boundary processing.



Has the label on this setting caused confusion with your customers or your compliance team? Let me know in the comments how you explain it.
