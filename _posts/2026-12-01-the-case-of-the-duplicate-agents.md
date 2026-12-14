---
layout: post
title: "The Case of the Duplicate Agents"
date: 2026-12-01
categories: [copilot-studio, channels]
tags: [teams, teams-deployment, admin-center, app-manifest, alm, microsoft-365-copilot]
description: "A customer-inspired investigation into duplicate agent listings in Copilot, maker sharing, org publishing, and choosing who manages distribution."
authors: [ericsche, maxime-vignal]
agent_edition: github-copilot
image:
  path: /assets/posts/the-case-of-the-duplicate-agents/copilot-search-duplicate-results.png
  alt: "Copilot Plugins search showing two matching EricWeatherAgent cards"
mermaid: true
---

<style>
article > header .preview-img {
  aspect-ratio: auto;
  height: auto;
}
article > header .preview-img img {
  height: auto;
}
.content > p.text-center {
  margin-inline: auto;
}
#publishing-comparison li + li {
  border-top: 1px solid var(--main-border-color, #e1dfdd);
  padding-top: 0.75rem;
}
@supports (grid-template-rows: subgrid) {
  #publishing-comparison > section {
    display: grid;
    grid-template-rows: subgrid;
    grid-row: span 8;
  }
  #publishing-comparison ul {
    display: grid;
    grid-template-rows: subgrid;
    grid-row: span 7;
  }
}
</style>

We were working with a customer whose users were seeing the same agent twice in Copilot. Same name, same icon, two cards, and one perfectly reasonable question: **which one are we supposed to use?** They wanted to roll out an agent, not give everyone a spot-the-difference exercise.

Before blaming an overenthusiastic **Publish** button, we decided to retrace the journey with a small weather agent built in Microsoft Copilot Studio (MCS), powered by the [**Microsoft Copilot harness**](https://learn.microsoft.com/en-us/microsoft-copilot-studio/harnesses-overview#microsoft-copilot-harness). Through the **Teams + Microsoft 365** channel, into the Microsoft 365 admin center, with a ZIP file along the way: *suivez le guide*.

Let's investigate together to understand what's really happening behind the scenes: why two cards appeared, and how sharing, org publishing, and updates fit together. The first question isn't which publishing button to press. It's **what experience do we want: a team agent distributed by its maker, or an enterprise agent distributed through Agent 365 and the Microsoft 365 admin center?** Decide that first, then choose the publishing route and sharing controls to match.

## Part 1: Understanding the lay of the land

**Publishing in Studio makes the agent runnable on its configured channels. It doesn't put the agent in the organization's store.** Once the agent is published and connected to Teams and Microsoft 365 Copilot, there are two ways to get it in front of users: share it as the maker, or submit it for the organization to publish.

### Share it as the maker

The Microsoft Copilot harness supports [sharing with individual users, security groups, or the organization](https://learn.microsoft.com/en-us/microsoft-copilot-studio/agents-experience/authoring-share-agent). A sharing link lets people who already have access open and add the published agent; **sending the link doesn't grant access**. The maker manages who can use it in Studio, subject to tenant policy.

> **Org-wide use access is not org-wide discovery.** Enabling **Org-wide sharing for use access** lets people across the organization use the agent, but doesn't list it under **Shared with you**.
{: .prompt-warning }

To make it discoverable there, open the agent in Copilot Studio and select [**Share**](https://learn.microsoft.com/en-us/microsoft-copilot-studio/agents-experience/authoring-share-agent#share-an-agent-for-viewing-and-testing) in the main toolbar, next to **Publish**. Add the intended people or security groups, then confirm **Share**. Those explicitly shared users can then find the agent under **Shared with you**. This action doesn't publish it under **Built by your org**; that requires the org publishing workflow.

![Shared with you heading above the EricWeatherAgent card in Copilot](/assets/posts/the-case-of-the-duplicate-agents/copilot-shared-with-you-card.png){: .normal w="335" style="height: auto;" }
_The maker-shared listing in Copilot. Cropped to show only the heading and the agent card._
{: .text-center .mx-auto .my-4 style="max-width: 335px;" }

In the Microsoft Copilot harness experience covered here, publishing to the channel creates the maker-shared agent and its sharing link. Nobody has to receive or click that link for Agent 365 to govern the agent. Microsoft Learn also [documents automatic registration at creation](https://learn.microsoft.com/microsoft-agent-365/builder/agent-registry). Keep governance inventory separate from store distribution: an agent's presence in the Microsoft 365 admin center (MAC) isn't proof that it has an org-store listing.

### Publish it to the organization

The [Microsoft Copilot harness publish flow](https://learn.microsoft.com/en-us/microsoft-copilot-studio/agents-experience/publication-publish-agent#publish-your-agent-for-the-first-time) offers options to share the agent or add it to the organization catalog after publishing succeeds. In the channel experience used for this test, the org-store route was **Availability options → Show to everyone in my org → Submit to org catalog**. An admin reviews the submission under [**Agents → All agents → Requests**](https://learn.microsoft.com/microsoft-agent-365/admin/agent-requests) and can choose **Publish to store**. Despite the wording in Studio, the admin can scope who can install it to everyone or to selected users or groups. **Preinstalling it is optional.**

That integrated workflow matters: in the experience described here, it unifies the shared and org-published agent. Uploading the downloaded ZIP separately follows a different path, which we'll examine in Part 2.

![Built by your org heading above the EricWeatherAgent card in Copilot](/assets/posts/the-case-of-the-duplicate-agents/copilot-built-by-your-org.png){: .normal w="335" style="height: auto;" }
_The org-published listing in Copilot. Composite of two screenshot crops._
{: .text-center .mx-auto .my-4 style="max-width: 335px;" }

> **Teams and Copilot: check your tenant's unified-management status.** The admin experience depends on whether the tenant has moved to [**Unified agent and app management**](https://learn.microsoft.com/en-us/microsoftteams/uam-tac-mac).
>
> **Before unification**, plan administrative actions in both portals: manage Copilot deployment in MAC, and [installation](https://learn.microsoft.com/en-us/microsoftteams/install-teams-apps) and [pinning](https://learn.microsoft.com/en-us/microsoftteams/teams-app-setup-policies#pin-apps) in the **Teams admin center (TAC)**. Publishing to both channels doesn't, by itself, preinstall or pin the agent in both clients.
>
> **After unification**, agent/app status, availability, and user-assignment settings are synchronized between MAC and TAC, reducing duplicate administration. Check installation and pinning for each target client: unification isn't a blanket guarantee that every deployment or pinning action has the same effect in both clients. In particular, verify the Teams app setup policy for Teams app-bar pinning.
{: .prompt-info }

### Maker sharing vs. org publishing

<div id="publishing-comparison" class="gap-3 mb-4" style="display: grid; grid-template-columns: repeat(auto-fit, minmax(min(100%, 20rem), 1fr));">
  <section class="border rounded-3" style="min-width: 0; padding: 1rem;">
    <h4 class="mt-0" data-toc-skip>Maker sharing</h4>
    <ul class="list-unstyled mb-0">
      <li class="mb-3"><strong>Discovery:</strong> Via a direct link if users have access, or under <strong>Shared with you</strong> when the maker explicitly shares with them or their security group using the agent's <strong>Share</strong> button. The org-wide use-access toggle alone doesn't list it.</li>
      <li class="mb-3"><strong>Availability:</strong> The maker grants access in Studio, subject to tenant policy.</li>
      <li class="mb-3"><strong>Preinstallation:</strong> <strong>No.</strong> Sharing gives users access but doesn't install the agent for them.</li>
      <li class="mb-3"><strong>Pinning:</strong> <strong>No.</strong> Maker sharing doesn't pin the agent on anyone's behalf.</li>
      <li class="mb-3"><strong>Teams mobile onboarding:</strong> <strong>Not through the sharing link.</strong> The link can't be used to install the agent in the Teams mobile client.</li>
      <li class="mb-3"><strong>Publisher record in MAC:</strong> <strong>Shared by creator.</strong></li>
      <li><strong>Admin controls:</strong> <strong>Assign new owner</strong>, but no <strong>Install</strong> button.</li>
    </ul>
  </section>
  <section class="border rounded-3" style="min-width: 0; padding: 1rem;">
    <h4 class="mt-0" data-toc-skip>Org publishing</h4>
    <ul class="list-unstyled mb-0">
      <li class="mb-3"><strong>Discovery:</strong> In <strong>Built by your org</strong> in Copilot or <strong>Built for your org</strong> in Teams, if included in the rollout.</li>
      <li class="mb-3"><strong>Availability:</strong> An admin approves the listing and uses <a href="https://learn.microsoft.com/en-us/microsoft-agent-365/admin/agent-details#agent-availability-and-installation"><strong>Available to</strong></a> to choose who can discover and install it.</li>
      <li class="mb-3"><strong>Preinstallation:</strong> <strong>Yes.</strong> An admin can use <a href="https://learn.microsoft.com/en-us/microsoft-agent-365/admin/agent-details#agent-availability-and-installation"><strong>Installed for</strong></a> for everyone or for selected users or groups. Teams deployment also depends on the tenant's unified-management configuration, as described above.</li>
      <li class="mb-3"><strong>Pinning:</strong> <strong>Yes.</strong> An admin can use <a href="https://learn.microsoft.com/en-us/microsoft-agent-365/admin/agent-details#view-agent-details"><strong>Pin for users</strong></a> on supported channels. Verify <a href="https://learn.microsoft.com/en-us/microsoftteams/teams-app-setup-policies#pin-apps">Teams app setup policies</a> separately for Teams app-bar pinning.</li>
      <li class="mb-3"><strong>Teams mobile onboarding:</strong> <strong>Admin-managed distribution.</strong> Make the agent available through the org store or <a href="https://learn.microsoft.com/en-us/microsoft-agent-365/admin/agent-details#agent-availability-and-installation">preinstall it for the intended audience</a>, subject to client support. Users don't have to open the maker's sharing link.</li>
      <li class="mb-3"><strong>Publisher record in MAC:</strong> <strong>Published by your org.</strong></li>
      <li><strong>Admin controls:</strong> <strong>Available to</strong> controls who can install it; <strong>Install</strong> is a separate admin action.</li>
    </ul>
  </section>
</div>

> **Teams mobile: don't rely on the sharing link for installation.** Use org-store distribution or admin-managed preinstallation where supported. This restriction concerns [**installation through a sharing link in Teams mobile**](https://learn.microsoft.com/en-us/microsoft-copilot-studio/publication-add-bot-to-microsoft-teams), not whether an already installed agent can be used on a supported mobile client. Validate other mobile hosts separately.
{: .prompt-warning }

### Agent versions: what actually changes?

Both `EricWeatherAgent` entries initially showed `1.0.0` in the admin center. The numbers matched, but they didn't follow the same update process. The distinction is between the **live agent version** published from Studio and the **manifest/package version** approved for the org listing.

**For the maker-shared agent, every successful publish in Copilot Studio bumped the version shown on its admin-center record.** Saving edits only updates the draft. **Publish** creates and automatically increments the [live version for the Microsoft Copilot harness](https://learn.microsoft.com/en-us/microsoft-copilot-studio/agents-experience/publication-fundamentals-publish-channels#versioning). In our example, the shared entry went from `1.0.0` to `1.0.4`. That gives the maker a way to track the latest published release when checking what users get through the shared link.

![EricWeatherAgent's Shared Agent record in the Microsoft 365 admin center showing Version 1.0.4](/assets/posts/the-case-of-the-duplicate-agents/shared-agent-version.png){: .normal w="912" style="height: auto;" }
_After republishing in Studio, the maker-shared entry shows version `1.0.4`._
{: .text-center .mx-auto .my-4 style="max-width: 912px;" }

**For the org-published listing, the version identifies the approved app package, not the agent's live capabilities.** Republishing the agent in Studio alone doesn't bump that manifest/package version. To update the org listing's manifest and packaged assets, an admin has to approve or apply a new package to the existing listing. There are two routes:

- **Submit from Copilot Studio.** Use the channel's built-in org publishing flow to submit the updated manifest/package for approval. The admin opens [**Agents → All agents → Requests**](https://learn.microsoft.com/en-us/microsoft-agent-365/admin/agent-requests#requested-agents-pending-update), finds the pending update, and selects **Update in store**. Until approval, the listing retains its previously approved package and metadata. That doesn't freeze the underlying agent's capabilities at the time that package was approved.
- **Send the admin an updated ZIP.** For a manually uploaded listing, [increase the top-level `version` in `manifest.json` and keep the app `id` unchanged](https://learn.microsoft.com/en-us/microsoftteams/platform/concepts/deploy-and-publish/appsource/post-publish/overview#publish-updates-to-your-app). `manifestVersion` is the [schema version](https://learn.microsoft.com/en-us/microsoft-365/extensibility/schema/root), not the app's release number. The admin uses [**Update in store** on the existing app](https://learn.microsoft.com/en-us/microsoft-agent-365/admin/agent-details#view-agent-details), not **Add agent**.

#### Do we need to update the org manifest every time we click Publish in Copilot Studio?

**No.** Here we're talking about the **app manifest and its packaged assets**, not the agent's capabilities. The package contains `manifest.json` and assets such as the logo. The manifest describes the app's identity, presentation, and channel configuration, including details such as its **name, description, package version, and starter prompts**. It isn't a snapshot of the agent's live instructions, knowledge, skills, or tools.

If those manifest details and packaged assets haven't changed, there's no new package to submit for admin approval just because you updated the agent in Studio. If you change the listing's name, description, logo, starter prompts, or other manifest settings, submit an updated package.

Agent updates follow a separate path: [**Publish** replaces the previous live agent version](https://learn.microsoft.com/en-us/microsoft-copilot-studio/agents-experience/publication-publish-agent#publish-updates-to-your-agent). Users who already have access can use the updated agent through the existing listing, even while the store's manifest/package version still says `1.0.0`. To check the agent's behavior, start a new conversation and test the change itself; the store version isn't a capabilities indicator.

For the separate task of promoting the agent between development, test, and production environments, see [ALM for Copilot Studio Agents: The Foundation]({% post_url 2026-05-20-alm-copilot-studio-agents-foundation %}). Environment promotion and store distribution are separate decisions.

## Part 2: One weather agent, two registry entries

Let's start where the confusion matters most: in front of the user. A search for `EricWeatherAgent` on Copilot's **Plugins** page returns two cards with the same name, icon, and publisher. Nothing in those results tells the user which listing came from the maker and which one was published by the organization.

![Copilot Plugins search for ericweatherAgent showing two matching EricWeatherAgent cards side by side, with the same icon and publisher](/assets/posts/the-case-of-the-duplicate-agents/copilot-search-duplicate-results.png){: .normal w="719" style="height: auto;" }
_The user's dilemma: two matching cards, with no visible clue about which one to add._
{: .text-center .mx-auto .my-4 style="max-width: 719px;" }

If your rollout relies on **making the agent available in the store**, rather than preinstalling it for users, this matters. People have to find and add the agent themselves. "Search for EricWeatherAgent and add it" suddenly leaves them with a choice they have no information to make. The only thing we wanted to see twice was rain in the forecast.

We reproduced the scenario with a small weather agent. After publishing it to the **Teams + Microsoft 365** channel, we downloaded its app-package ZIP and uploaded it in MAC. We also used **Share** in the agent's main toolbar in Studio to explicitly share it with named users or security groups. That combination put the maker-shared listing under **Shared with you** and the ZIP-uploaded listing under **Built by your org** in front of the same audience. **The user-facing duplication came from overlapping distribution paths, not from the ZIP file alone.**

### Seeing double in Agent 365

Switching to the admin view didn't immediately make things clearer. In MAC's **Agent 365** registry, under **Agents → All agents → Registry**, there were two rows for `EricWeatherAgent`. Both said **Available**, had the same name, icon, publisher, and version, and listed Copilot and Teams as channels. *Cherchez l'erreur.*

![Agent 365 registry in the Microsoft 365 admin center showing two matching EricWeatherAgent rows, both marked Available](/assets/posts/the-case-of-the-duplicate-agents/admin-center-agent.png){: .normal w="2260" style="height: auto;" }
_The admin sees double, too. Tenant-wide counts and the environment ID are omitted._
{: .text-center .mx-auto .my-4 style="max-width: 2260px;" }

At first glance, the admin has the same problem as the user: the matching names don't explain what each entry represents. In this ZIP-based scenario, one was the **maker-shared agent created by publishing in Studio**; the other was the **org-published identity created separately by uploading the ZIP**. These were distinct distribution identities, not two independent projects in Studio.

The distinction from the integrated workflow is important. **In the Microsoft Copilot harness experience described here, publishing through Studio's integrated org-catalog workflow unified the shared and org-published agent into one registry entry. Uploading the ZIP separately left two entries to manage.**

> **Scope of this observation:** The single-entry result describes the Microsoft Copilot harness experience covered here. [Microsoft Learn's broader registry guidance](https://learn.microsoft.com/microsoft-agent-365/admin/agent-registry-overview#agent-types) also describes multiple publisher records as expected, including after approval. Don't assume every agent type or tenant lifecycle will produce the same registry count.
{: .prompt-warning }

### Telling the two records apart

Open each entry and check its **publisher type** and the controls available. We're distinguishing two publishing records for the same underlying agent, not two different sets of weather expertise.

![Two admin-center screenshots side by side: the maker-shared entry on the left shows Assign new owner with no Install button; the org-managed entry on the right shows Install and All users selected under Available to](/assets/posts/the-case-of-the-duplicate-agents/admin-controls-side-by-side.png){: .normal w="1852" style="height: auto;" }
_Our example: the maker-shared entry on the left, the org-published entry on the right._
{: .text-center .mx-auto .my-4 style="max-width: 1852px;" }

The **Shared by creator** entry had **Assign new owner**, but no **Install** button. Its **Available to** pane said **Shared agents don't have availability settings**: this wasn't the record where an admin could configure store availability.

The **Published by your org** entry had **Install** and an **Available to** audience selector. This was the record for managing org distribution. **All users** under **Available to** meant users could find and install it themselves; it didn't mean the agent had already been preinstalled for everyone.

We also compared the org-distributed link with the one copied from Studio. They had **different `titleId` values**. Voilà: the same underlying agent, but two distribution records, two links, and different admin controls.

## Part 3: Choose the experience before you publish

**Start with the user experience and the owner of distribution, not the package format.** For a **team agent**, the maker manages sharing with the people or groups who need it. For an **enterprise agent**, the organization manages the rollout through the Agent 365 workflow and the Microsoft 365 admin center. These are distribution strategies, not different harnesses.

The diagram below shows those choices and the registry behavior observed in this Microsoft Copilot harness scenario.

```mermaid
flowchart TD
    strategy{"Choose the user experience<br/>Who owns distribution?"}
    strategy -->|Team agent| maker["Publish, then use Share in Studio's main toolbar<br/>Add people or security groups"]
    maker --> shared["Shared with you<br/>Visible to explicitly shared users"]

    strategy -->|Enterprise agent| route{"Choose the org-publishing route"}
    route -->|Integrated workflow| integrated["Studio submission + Agent 365 approval<br/>Unified agent: one registry entry"]
    route -->|Separate ZIP upload| zip["Maker-shared + org-published identities<br/>Two registry entries"]

    integrated --> admin["Microsoft 365 admin center<br/>Plus Teams admin center where required"]
    zip -->|Org-published entry| admin
    admin --> org["Built by your org<br/>Enterprise discovery and installation"]

    zip -.-> overlap{"Same end users also see<br/>the explicitly shared maker listing?"}
    overlap -->|Yes| duplicate["Shared with you + Built by your org<br/>Two cards and user confusion"]
    overlap -->|No| clear["One discovery route for org users<br/>Admin distinguishes the two records with tags"]
```

**For an enterprise rollout, use the integrated Studio-to-Agent 365 approval workflow where possible, then manage distribution in MAC, accounting for the tenant's Teams/Copilot unification status.** Use [**Available to** and **Installed for**](https://learn.microsoft.com/en-us/microsoft-agent-365/admin/agent-details#agent-availability-and-installation) for discovery and preinstallation, and [**Pin for users**](https://learn.microsoft.com/en-us/microsoft-agent-365/admin/agent-details#view-agent-details) where supported. Include the required Teams admin actions described in Part 1.

For related Microsoft Copilot harness governance beyond store distribution, see the [cost control and governance walkthrough]({% post_url 2026-08-07-copilot-harness-cost-governance %}), which separates maker development from funded production usage.

If you use the separate ZIP route, the two admin records don't have to become two choices for users. Don't also explicitly share the maker-shared agent with the enterprise audience through named people or groups in Studio. Keep their discovery and installation on the org-published listing; the extra record is then an administrative concern, not a user-facing dilemma.

> **Keep the necessary use access in Studio.** In this scenario, that means keeping **Org-wide sharing for use access** enabled, which doesn't by itself populate **Shared with you**. Avoiding explicit maker sharing isn't the same as removing the permissions users need to talk to the agent.
{: .prompt-warning }

### Keep the admin complexity visible with tags

For the ZIP-based route, make the two records easy to recognize. Open each entry in the registry and use [**Add tag**](https://learn.microsoft.com/en-us/microsoft-agent-365/admin/agent-details#tag-an-agent), choosing labels such as **Maker-shared** and **Enterprise** from your organization's available tags. Admins can configure those labels in **Agent settings** if needed.

The tags appear on the agent's page and in the registry's **Tags** column, where admins can also filter by tag. They're visual labels, not a merge operation or an access control: **tags help the administrator distinguish the records; the publishing and sharing strategy keeps users from seeing double.**

### Already seeing double?

First agree whether this is a maker-distributed team agent or an admin-distributed enterprise agent. For the ZIP-based enterprise rollout, check for overlapping explicit sharing, confirm that users retain use access before withdrawing the parallel maker-sharing distribution, and label the records for admins.

> **Don't block the shared agent to remove a duplicate listing.** In this scenario, selecting [**Block**](https://learn.microsoft.com/en-us/microsoft-agent-365/admin/agent-actions#block-or-unblock-agents) on the **Shared by creator** record blocks the underlying Copilot Studio agent, not just its shared publication. Both publication paths use that same agent, so **users also lose access through the Published by your org listing**. Resolve overlapping discovery by adjusting explicit sharing and org distribution, rather than blocking the agent.
{: .prompt-warning }

In a follow-up article, we'll walk through the transition from maker sharing to org publishing, with a focus on moving distribution to the admin-managed listing while preserving user access.

Then test with a non-maker account: find the intended listing, add it, and send a real prompt. **Choose the experience first. Let the publishing workflow and distribution owner follow that choice.** The forecast should be easier to read than the publishing strategy.
