# MCS CAT Blog

## What is the purpose of this blog?
The Microsoft Copilot Acceleration Team (CAT) Blog for Copilot Studio (MCS) is intended to be a **technical** notebook for sharing quick, practical patterns and snippets that are useful in customer scenarios but don’t fit into formal documentation or guidance. 
The public site is https://microsoft.github.io/mcscatblog/.

More specifically, this blog is meant to be:
- **Fast** - A **public self-controlled** platform where contributors can post without waiting for approvals or adhering to external publishing cadences. 
- **Semi-formal** - A place for **semi-formal content** like technical samples, workarounds, and implementation notes—that are too specific or low-level for official guidance. 
- **Collaborative** - A **collaborative space** where anyone can contribute, with the idea that mature patterns might eventually flow into formal documentation or guidance. 
- **Connected** - A way to **amplify original content**, such as personal videos or LinkedIn posts, provided the contributor adds meaningful value and doesn’t simply echo existing material.

This blog should not be used to compensate for missing or inaccurate documentation. Contributors should avoid cannibalizing formal guidance by clearly distinguishing between temporary specific patterns and stable high-level recommendations.

## What to post?

- How to use a specific combination of features in a specific use case
- Commentary on specific business use cases or agent approaches
- Point-in-time workarounds until a feature is released
- Detailed steps or updates to documentation that help resolve issues

## What not to post?

- General feature usage guides
- High-level guidance that belongs in formal documentation
- Content that compensates for missing or inaccurate documentation (fix the docs instead)

## What are the guidelines for contributing to the blog?

The blog is hosted on GitHub Pages under https://microsoft.github.io/mcscatblog/. It uses Jekyll for static site generation and Chirpy as the theme.

How to contribute:
1. Join the repo: Share your GitHub username with Adi to be added as a contributor.
2. Clone the repo and create a new branch.
3. Write your post in Markdown (.md) format under the _posts folder.
    - Follow naming conventions: include the date and post name.
    - Include metadata (front matter): title, date, categories, tags, author info.
    - You can embed images, videos, and other static files.
4. Test locally using: bundle exec jekyll serve --livereload --baseurl /mcscatblog.
5. Submit a pull request and notify Adi for merging.

## Authoring tips

- Use https://chirpy.cotes.page/posts/write-a-new-post/ for formatting and embedding media.
- You can link your author profile to social accounts like Twitter/X, LinkedIn.
- GitHub Copilot (especially with the Opus model) can assist with writing posts, but it may miss some conventions, so review the guide manually.

Learn about writing new posts in Chirpy: [Writing a New Post](https://chirpy.cotes.page/posts/write-a-new-post/)

## GitHub Actions maintenance

Workflow actions are pinned to full commit SHAs, with release versions in comments.
Verify replacement SHAs against the upstream action repository and retain these comments
when updating actions. Pins prevent mutable action tags from changing the selected code;
they do not freeze hosted runner images, downloaded tools, or nested action references.

Dependabot checks GitHub Actions weekly and groups version updates into one pull request.
The seven-day cooldown delays newly released versions until an eligible scheduled check;
it does not delay security updates. GitHub Actions supports `default-days`, not the
SemVer-specific cooldown options. See the [Dependabot options reference](https://docs.github.com/en/code-security/reference/supply-chain-security/dependabot-options-reference#cooldown).
Updates still need review and merging, including compatibility checks for major upgrades.
This configuration does not maintain Ruby gems or npm packages.

The PR preview check builds Jekyll without production secrets. Dependabot PRs do not need
production secrets, and preview comments run in a separate workflow. Production deployment
also checks site links, updates Algolia, and deploys to GitHub Pages. Changes limited to
`.github/**` and `README.md` do not trigger deployment automatically; after merging workflow
updates, run **Build and Deploy** manually on `main` and verify it succeeds.

## Theme customizations (read before upgrading Chirpy)

This site is built on the **upstream `jekyll-theme-chirpy` gem** (see `Gemfile`). The
items below are **local additions on top of the theme**. They are not part of Chirpy and
will **not** receive upstream updates automatically.

> ⚠️ **Use at your own peril.** These customizations are maintained by us, not by the
> Chirpy project. When bumping the `jekyll-theme-chirpy` version in the `Gemfile`, review
> each item below against the new gem version. Anything that overrides or copies a theme
> file is the most likely thing to break.

### Homepage layout

The homepage shows pinned posts, then Latest, then the topic grid. The hero's
**Browse by topic** link jumps directly to the grid. Set `home_latest_count` in
`_config.yml` to adjust the preview size (currently 6); pinned posts are excluded
from that count. **All posts** opens `/latest/`, a full chronological
feed including pinned posts, with a **Back to home** button. `paginate` controls
that feed's page size (currently 12), and `paginate_path` keeps its pagination
under `/latest/`. The homepage has no pagination.
Both pages use the `home` layout and shared post cards so Chirpy preserves
linked header images instead of turning them into article lightbox links.

### Full-text subscription feed

Subscribe at https://microsoft.github.io/mcscatblog/feed.xml. The Atom feed includes
the full article bodies of the five newest published posts, including code and
images. Interactive embeds and media link back to the web article.

`assets/feed.xml` overrides Chirpy's summary-only feed, and
`_plugins/feed-content.rb` prepares article HTML with absolute links and image
URLs, without executable scripts or page stylesheets. The feed skips the HTML
compression layout to preserve code whitespace. Review the template against the
theme's `assets/feed.xml` when upgrading Chirpy.

### Agent harness edition pill

Shows a small pill under the post title indicating which Copilot Studio build harness a
post is about: the **Standard harness** or the **Microsoft Copilot harness**. **Every post
must set this field — the build fails otherwise** (enforced by
`_plugins/validate-agent-edition.rb`). Set it in front matter:

```yaml
agent_edition: standard   # one of: standard | github-copilot | customer-conversation | both | declarative-agent
```

- `standard` — applies to Standard-harness agents (includes generative orchestration)
- `github-copilot` — applies to Microsoft Copilot harness agents; renders a "Microsoft Copilot harness" pill
- `customer-conversation` — applies to Customer Conversation harness agents (Customer Assist Agents); renders a "Customer Conversation harness" pill
- `both` — applies to both; renders a neutral "Both harnesses" pill
- `declarative-agent` — applies to Microsoft 365 Copilot declarative agents rather than a Copilot Studio harness; renders a "Declarative agent (Microsoft 365 Copilot)" pill
- `classic` / `modern` — **deprecated aliases** for `standard` / `github-copilot`, still
  accepted so older drafts don't break; prefer the canonical values

The front-matter value remains `github-copilot`; only the display name has changed.

| File | What it is | Upgrade risk |
| ---- | ---------- | ------------ |
| `_layouts/post.html` | **Full copy** of the gem's `post.html` with a pill block added in `<header>` (look for the `LOCAL OVERRIDE` comment). | **High.** This is a frozen copy. If Chirpy changes its own `post.html` (new meta, TOC, image handling, etc.), those changes are silently lost. On each upgrade, diff our copy against `$(bundle show jekyll-theme-chirpy)/_layouts/post.html` and re-apply the pill block onto the new version. |
| `assets/css/jekyll-theme-chirpy.scss` | `.agent-edition-pill` styles appended at the end. | **Low.** Self-contained classes appended after the theme import; unlikely to collide. Verify the `@use 'main...'` import line at the top still matches the gem. |
| `_plugins/validate-agent-edition.rb` | Build-time validator that fails the build if any post is missing a valid `agent_edition`. | **Low.** Plugin-only; runs because `pages-deploy.yml` builds with our own Jekyll (not GitHub Pages safe mode). If you ever switch to safe mode, custom plugins won't run and this check is silently skipped. |

To re-sync the layout after an upgrade:

```shell
diff _layouts/post.html "$(bundle show jekyll-theme-chirpy)/_layouts/post.html"
```

Re-apply the `LOCAL OVERRIDE` block to the new layout, then rebuild.

## Chirpy Theme Info

[![Gem Version](https://img.shields.io/gem/v/jekyll-theme-chirpy)][gem]&nbsp;
[![GitHub license](https://img.shields.io/github/license/cotes2020/chirpy-starter.svg?color=blue)][mit]

When installing the [**Chirpy**][chirpy] theme through [RubyGems.org][gem], Jekyll can only read files in the folders
`_data`, `_layouts`, `_includes`, `_sass` and `assets`, as well as a small part of options of the `_config.yml` file
from the theme's gem. If you have ever installed this theme gem, you can use the command
`bundle info --path jekyll-theme-chirpy` to locate these files.

The Jekyll team claims that this is to leave the ball in the user’s court, but this also results in users not being
able to enjoy the out-of-the-box experience when using feature-rich themes.

To fully use all the features of **Chirpy**, you need to copy the other critical files from the theme's gem to your
Jekyll site. The following is a list of targets:

```shell
.
├── _config.yml
├── _plugins
├── _tabs
└── index.html
```

To save you time, and also in case you lose some files while copying, we extract those files/configurations of the
latest version of the **Chirpy** theme and the [CD][CD] workflow to here, so that you can start writing in minutes.

## Usage

Check out the [theme's docs](https://github.com/cotes2020/jekyll-theme-chirpy/wiki).

## Contributing

This repository is automatically updated with new releases from the theme repository. If you encounter any issues or want to contribute to its improvement, please visit the [theme repository][chirpy] to provide feedback.

## License

This work is published under [MIT][mit] License.

[gem]: https://rubygems.org/gems/jekyll-theme-chirpy
[chirpy]: https://github.com/cotes2020/jekyll-theme-chirpy/
[CD]: https://en.wikipedia.org/wiki/Continuous_deployment
[mit]: https://github.com/cotes2020/chirpy-starter/blob/master/LICENSE
