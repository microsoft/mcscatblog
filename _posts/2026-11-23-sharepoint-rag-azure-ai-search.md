---
layout: post
title: "From Question to Cited Answer: SharePoint RAG with Azure AI Search in Copilot Studio"
date: 2026-11-23
categories: [copilot-studio, knowledge]
tags: [azure-ai-search, sharepoint, knowledge-sources, citations, evals, retrieval-patterns, logic-apps]
description: "A repeatable path from a large SharePoint engineering estate to cited answers in Copilot Studio: start with one library, make ingestion auditable with Azure AI Search, and test answers and abstentions before you expand."
author: [mmonisha, billingsam3]
agent_edition: standard
image:
  path: /assets/posts/sharepoint-rag-azure-ai-search/header.png
  alt: "From Question to Cited Answer: SharePoint flows through a Logic App and Azure OpenAI into Azure AI Search, which a Copilot Studio agent queries to give a cited answer"
  no_bg: true
published: true
mermaid: false
---

An engineer asks a simple question: what requirement applies to this design? The answer is somewhere in SharePoint. Finding it means knowing which library to open, which document to trust and which revision applies.

We built this with a public-sector engineering organization. Engineers wanted to ask questions in plain language and get procedures, standards and guidance back without knowing the file name. The content was spread across 60,000 to 80,000 files. Every answer needed a link to its source, because a load rating or bolt torque you can't check is worse than no answer.

We started small: one library, real questions and a clear idea of what a good answer looks like. This post covers what we configured in SharePoint, Azure AI Search and Copilot Studio, how we tested it and what to plan before you expand. Everything is in a sample you can run: [SharePoint RAG with Azure AI Search](https://github.com/microsoft/CopilotStudioSamples/tree/main/authoring/solutions/sharepoint-aisearch-rag) in the Copilot Studio Samples repo.

We worked in two settings:

| | Customer pilot | Demo kit lab |
|---|---|---|
| Purpose | Prove the architecture on the customer's own library | Let others reproduce it with known answers |
| Content | One engineering library | A synthetic 10-file engineering library |
| Environment | Copilot Studio in GCC with commercial Azure resources | A developer environment |

The test results in this post come from the lab. Neither setting tested the full estate or production use.

## Is this the right pattern?

Try the native option first. [SharePoint as a knowledge source](https://learn.microsoft.com/microsoft-copilot-studio/knowledge-add-sharepoint) is simpler, needs no Azure resources and respects each user's SharePoint permissions. Use this pattern when you need control over what gets indexed and how it's retrieved. Three things pointed us here:

| Consideration | Why it pointed to Azure AI Search |
|---|---|
| Licensing | Not every engineer had a Microsoft 365 Copilot license. SharePoint knowledge still works for them, but without a license it processes files only up to 7 MB, and the team wanted the same retrieval for every engineer |
| Cloud | The pilot ran in Copilot Studio in GCC, where [Azure AI Search isn't available as a knowledge source](https://learn.microsoft.com/microsoft-copilot-studio/requirements-licensing-gcc) but the [Azure AI Search connector](https://learn.microsoft.com/connectors/azureaisearch/) is |
| Auditability | With tens of thousands of files, the team needed to know which files were indexed, which were skipped and why |

In exchange for that control, you own ingestion, the index schema and retrieval quality.

> The index doesn't carry SharePoint permissions. Anyone who can use the agent can retrieve every indexed passage. Index only content that everyone using the agent is allowed to see, or build and test permission filtering first.
{: .prompt-warning }

If you've read [Connecting to Custom Knowledge Sources in Copilot Studio]({% post_url 2025-09-24-copilot-studio-custom-knowledge-source %}), this is a similar idea. The difference is that the agent calls Azure AI Search as a **tool** and decides when to use it.

## How it fits together

![SharePoint RAG with Azure AI Search and Copilot Studio](/assets/posts/sharepoint-rag-azure-ai-search/architecture.png)
_SharePoint files flow through a Logic App into Azure AI Search. The Copilot Studio agent queries the index through the Azure AI Search connector tool._

There are two paths.

**Ingestion.** The [Import data wizard's SharePoint (Logic Apps) option](https://learn.microsoft.com/azure/search/search-how-to-index-logic-apps) creates a Logic App and an index. The Logic App reads files from the library, extracts the text, splits it into chunks, gets an embedding for each chunk from Azure OpenAI and writes it all to Azure AI Search.

**Conversation.** The agent uses the Azure AI Search connector as a tool. It sends a search phrase, a vectorizer turns the phrase into a vector, Azure AI Search returns the closest passages, and the agent answers with a link to the source.

Check each step in order:

1. **Source access.** The Logic App can read every file, including those in subfolders.
2. **Extracted text.** Each file produced text, or was logged as needing more work.
3. **Indexed content.** The index has the expected number of files, each with text and a source link.
4. **Search results.** A query sent straight to Azure AI Search returns the right passage.
5. **Cited answer.** The agent uses that passage and links to the source.

When the agent says it can't find something, the cause is usually at step 1, 2 or 3, not in the instructions.

## Adjust the ingestion workflow

The wizard gives you a working start. Engineering libraries add nested folders, reused file names, revisions and scanned documents, so we changed four things. The sample's `patch_workflow.py` applies all of them, and the [sample README](https://github.com/microsoft/CopilotStudioSamples/tree/main/authoring/solutions/sharepoint-aisearch-rag) has the step-by-step setup.

- **Include nested folders.** Depending on the template version, the generated **Get files** step may list only the top level of the library, so the patch includes nested items explicitly.
- **Build each chunk key from the file's full path.** Libraries reuse names like `Pump-Spec.docx` in every discipline. A key built from the file name lets one file overwrite the other.
- **Skip files with no extracted text.** A scanned PDF becomes an empty chunk that can match unrelated questions. Logging it instead shows you where you need OCR.
- **Add a `source_url` field.** Engineers need to open the actual spec, not trust a summary.

Then add a [query vectorizer](https://learn.microsoft.com/azure/search/vector-search-how-to-configure-vectorizer) to the index's vector profile, using the same embedding deployment as ingestion. It's easy to miss: ingestion works without it, and the agent only fails once someone asks a question.

> Use the same embedding model for ingestion and queries. `text-embedding-3-small`, which we used, is scheduled to retire on February 9, 2028 in commercial Azure, where the pilot's Azure OpenAI resource runs. If your Azure resources are in Azure Government, the date is April 15, 2027. Check the [commercial](https://learn.microsoft.com/azure/foundry/openai/concepts/model-retirement-schedule) and [Azure Government](https://learn.microsoft.com/azure/foundry/openai/concepts/model-retirement-schedule-gov) retirement schedules, since dates can change. Changing models means reindexing.
{: .prompt-info }

## Test the index before you build the agent

This was the most useful habit from the whole project. Test steps 3 and 4 directly, before anyone opens Copilot Studio. If retrieval fails here, it fails in the agent too, and no instruction will fix it.

The sample has two read-only scripts. `check_index.py` checks the index setup and counts files, empty chunks and missing links. `query_test.py` runs each test question as the same vector query the connector sends and reports whether the right file comes back. A `MISS` means the passage isn't reachable yet. Fix it now, while you're working with one system instead of two.

> Keep the answer key out of the SharePoint library. If it gets indexed, it's the perfect match for every question.
{: .prompt-tip }

## Configure the connector tool

Create the agent, turn off general knowledge and web search, and add the Azure AI Search connector as a tool with the natural-language vector search action. Or import the solution from the sample, which has the tool already set up. For testing we connected with an admin key. Use Microsoft Entra ID beyond testing.

Two settings made the biggest difference.

**Enter table inputs as Power Fx.** Vectorized Fields and Select Fields are table inputs. Typed as plain text, they're ignored, and every field comes back, including 1,536 numbers per result from the vector field. Enter them as formulas: `["text_vector"]` and `["chunk","title","parent_id","chunk_id","source_url"]`. Then check a test run in the activity map. You should see five results with text, title and `source_url`, and no vectors.

**Keep the search phrase close to the question.** When AI fills Search Text, it follows the input's description. With the default description, it added document numbers, quotes and revision letters the user never typed, which pulled the search toward the wrong documents. We replaced it with:

> The user's question restated as a short natural-language search phrase. Do not add document IDs, revision letters, quotes, or operators unless the user typed them.
{: .prompt-info }

That one change fixed a whole class of "right question, wrong documents" results.

## Give the agent an answer contract

A useful engineering answer is more than a number. These are the rules in the agent we tested, and why each one is there:

- **Always call the tool and answer only from its results.** Engineering questions sound generic, and the model knows a plausible answer. Plausible isn't the organization's spec.
- **If the answer isn't there, say so.** The agent replies *I could not find this in the engineering documents*. A fixed phrase is easy to test and easy for users to recognize.
- **Use the highest revision**, and say when an older one is superseded. Vector search doesn't know revision order (see below).
- **Use the folder path to tell same-named files apart.** Two files called `Pump-Spec.docx` can describe two different pumps.
- **Cite the title and revision with a link**, so engineers can check where the answer came from.
- **Lead with the value, then the citation.** Short answers are easier to check.
- **Include directly related requirements.** A test pressure without its test duration is half an answer.
- **Cite each source once, as a markdown link.** Before this rule, answers repeated sources and showed raw citation markers.

The revision rule came from a lab test. A value changed between Rev A and Rev B of a spec. Rev A scored 0.760 and Rev B scored 0.753, so the outdated document ranked first. With the rule, the agent answered from Rev B.

The exact text is in `agent/instructions.txt` in the sample. For more on keeping answers complete, see [Defeating Oversummarization in AI Agents]({% post_url 2026-01-23-copilot-studio-defeating-oversummarization %}).

> One rule we'd add: quote numbers and units exactly as written. It wasn't in our tested set, so test it with your own questions.
{: .prompt-tip }

> Instructions guide the agent; they don't control what it can see. The revision rule worked because both revisions were in the results. Permissions and choosing the right revision belong in the index and the query too.
{: .prompt-warning }

## Test answers and "not found" answers

Decide what a correct answer looks like before you test: the passage, the value, the revision and the link. For example, *"What is the maximum operating pressure in ENG-ME-0001?"* should return **175 psi** from Rev B. Rev A's 150 psi is superseded. *"What is the elevator inspection frequency at the bus terminal?"* should return the not-found phrase, because no document covers it.

We tested the 10 lab questions two ways: by hand in the test pane, where all 10 passed, and with [Copilot Studio agent evaluation](https://learn.microsoft.com/microsoft-copilot-studio/analytics-agent-evaluation-intro), using a test set that the sample's `make_eval_csv.py` builds from the answer key.

| Measure | Lab score |
|---|---|
| Meaning match | 100% |
| Tool use | 100% |
| Answer quality | 80% |

The two lower scores were the two not-found questions. The agent answered them correctly, but the answer quality evaluator rated "I couldn't find this" as unhelpful. Meaning match compares against the expected answer, so it scored them as passes.

> For an agent that answers from documents, a correct "not found" is a pass. Check those cases by hand, or use a method that compares against the expected answer.
{: .prompt-tip }

## Before you expand

| Area | What to do |
|---|---|
| Permissions | Index only content everyone using the agent may see, or add permission metadata and [security filters](https://learn.microsoft.com/azure/search/search-security-trimming-for-azure-search). Plan how SharePoint permission changes reach the index |
| Scanned and encrypted files | Add Azure AI Document Intelligence or an OCR skill for scanned drawings, and a separate path for files with encrypting labels |
| Revisions | Add `revision` and `status` fields to filter on, or use hybrid search with semantic ranking, so the right revision doesn't depend on instructions alone |
| Updates and deletions | Match the Logic App's schedule to how often documents change. The workflow adds and updates; add a delete step or rebuild the index periodically |
| Scale | Expand one discipline or project at a time. Run `check_index.py` and compare file counts with SharePoint at each stage |
| Operations | Check coverage, freshness, latency and cost before a wider rollout |

The pilot used Copilot Studio in GCC with commercial Azure resources. A working connection isn't an approval, so get sign-off on those data flows. This post doesn't cover GCC High.

The agent helps engineers find and understand evidence. Engineers still make the call.

## Takeaways

- **Start small and visible.** One library and real questions let you trace every document from SharePoint to a cited answer.
- **Check each step in order.** Source access, extracted text, indexed content, search results, then the cited answer.
- **Adjust ingestion for your library.** Nested folders, unique keys, a text check and a source link.
- **Write an answer contract.** The right revision, related requirements, one clean citation and a clear "not found".
- **Test "not found" answers as well as answers.** A correct "I couldn't find this" is a pass, so read your scores with that in mind.

Everything in this post is in the [SharePoint RAG with Azure AI Search sample](https://github.com/microsoft/CopilotStudioSamples/tree/main/authoring/solutions/sharepoint-aisearch-rag): the workflow patcher, the index and retrieval checks, the synthetic test library, an importable agent solution and the evaluation set.

Have you connected Copilot Studio to Azure AI Search? What led you to that over a native knowledge source? Share your experiences in the comments!
