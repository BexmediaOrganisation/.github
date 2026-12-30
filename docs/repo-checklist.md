# Bexmedia repo checklist

Use this to check an existing repo against the current Bexmedia standards. The steps around it are in the SOP [Bringing an existing repo up to date](https://bexmediastudio.monday.com/docs/18439746339).

Each item names the SOP it comes from. If an item and its SOP disagree, the SOP wins: follow the SOP, and tell the person you are working with that this checklist needs updating.

## How to run it

1. Get the version you are checking against: `gh api repos/BexmediaOrganisation/.github/commits/main --jq .sha`. Then read each SOP named below (see [CLAUDE.md](../CLAUDE.md) for how).
2. Check every item, and report each one as **pass**, **fail** or **not applicable**, with a short reason for anything that isn't a pass.
3. Fix the failures you can on one branch named `chore/bexmedia-standards`, in one pull request titled `chore: bring repo up to bexmedia standards`, following Commits and pull requests. In the same pull request, save the version from step 1 as the only line in `.github/bexmedia-standards`. Agents compare it with the latest version to see when the repo is behind.
4. End the report with a list of what only a person can do.

Never change repo settings, secrets or variables yourself, and never commit straight to main. Never invent a change to a doc you can't check against the code: ask instead.

## Settings

From [Starting a new repo](https://bexmediastudio.monday.com/docs/18439133662), Step 2A part B.

- [ ] Squash merging only, with its default message set to the pull request title.
- [ ] Merge commits and rebase merging switched off.
- [ ] Head branches delete themselves after merging.
- [ ] Public repos only: main is protected and needs a pull request.

If any of these fail, the fix is to re-run the setup script (Starting a new repo, Step 2). Report it for a person to do.

## Standard files

From [Starting a new repo](https://bexmediastudio.monday.com/docs/18439133662), Step 2A part C. The templates are in this repo's `templates` folder.

- [ ] `CLAUDE.md` is at the repo root, has the *Bexmedia standards* section at the top, and `AGENTS.md` points to it. Older repos may keep it in `.claude/CLAUDE.md`: move it to the root with `git mv`, fix its relative links, and remove any copy the setup script added, so there is only one.
- [ ] `.github/bexmedia-standards` exists and holds the version this check was done against.
- [ ] `.gitignore` includes every line of the template's `.gitignore`.
- [ ] `release-please-config.json` and `.release-please-manifest.json` exist, and the manifest's version matches the repo's latest version tag.
- [ ] If the release type isn't `simple` (for example `node`, because `package.json` has its own version), the config sets `"include-component-in-tag": false`. Without it, release-please looks for tags named like `name-v1.2.0`, misses the existing `vX.Y.Z` tags, and its first release PR lists every commit since the repo began. The version file (for example `package.json`) matches the manifest.
- [ ] The PR title check, Release and main guard workflows are in `.github/workflows`, and the Release workflow has the notify job.
- [ ] If the repo has its own pull request template, it has the *What changes for the team* section.

Public repos leave out the workflows and the release-please files.

## Releases

From [Versioning and releases](https://bexmediastudio.monday.com/docs/18438794583), Step 1.

- [ ] The secret `RELEASE_BOT_PRIVATE_KEY` exists. Check only that it is there, never its value.
- [ ] The Release workflow passes no `port` or `app-id` to the notify job and doesn't use `vars.NOTIFY_PORT` or `vars.RELEASE_BOT_APP_ID`: copy the notify and release-please jobs from the current template. Once that's done, the repo variables `NOTIFY_PORT` and `RELEASE_BOT_APP_ID` can be deleted (a person does this).
- [ ] Web apps only: a dev site and a live site are set up (Step 1B), and the app shows its version number.
- [ ] If the repo deploys outside GitHub Actions (for example a Cloud Build trigger), check the latest merge to main really deployed: look for the deploy's check on that commit. Older repos often deploy every push straight to live, which Step 1B replaces. Report anything that isn't deploying, or that changes live without a release, for a person to fix.
- [ ] Apps people download only: same app name with spaces on Windows and Mac, no version in it. Download files named `App-Name-V1.5.0.exe` and `.dmg`. Windows has an installer with a fixed identity and a Start menu entry. The update button installs the newest version. If missing, report it for a person: it needs a ticket.

## Matt Pocock's skills

From [Building with AI](https://bexmediastudio.monday.com/docs/18439287632), Step 2.

- [ ] `docs/agents/issue-tracker.md` exists.
- [ ] The glossary is `GLOSSARY.md` (or `GLOSSARY-MAP.md`), not `CONTEXT.md` (or `CONTEXT-MAP.md`), and `docs/agents/domain.md` names `GLOSSARY.md`.

## Self-contained repo

From [Keeping a repo self-contained](https://bexmediastudio.monday.com/docs/18445935517). Do the first item before anything else on this checklist, from the main chat, not a subagent.

- [ ] Every folder in `git worktree list` is inside the repo. Move in any that aren't (Step 1).
- [ ] `.gitignore` doesn't ignore the whole `.claude/` folder if the repo keeps shared files in it, such as skills or settings.
- [ ] Vitest, Jest and ESLint skip `.claude/worktrees/` and `.tmp/`. In Jest, each path starts with `<rootDir>/`, or tests stop running inside worktrees.
- [ ] Repos that use Docker: `.dockerignore` has `.claude/worktrees/` and `.tmp/`.
- [ ] Builds and build caches go in ignored folders inside the repo.

## Pull requests and branches

From [Commits and pull requests](https://bexmediastudio.monday.com/docs/18438793528).

- [ ] Every open pull request's title uses the `type: what changed` format.
- [ ] List any branches whose work isn't in main. Don't delete them: report them.
- [ ] List the commits pushed straight to main since the latest version tag. They go into the first release PR (Versioning and releases, Step 2), so check that's what the person expects.
- [ ] No doc restates the git workflow in a way that disagrees with the SOP, for example "commit straight to main", trunk-based development, or commit types the PR title check rejects (`style`, `perf`, `build`). Replace that text with a link to the SOP rather than a copy of it.

## Docs

From [Versioning and releases](https://bexmediastudio.monday.com/docs/18438794583), Step 2.

- [ ] `README.md`, `GLOSSARY.md`, `docs/adr/`, `CLAUDE.md`, `AGENTS.md`, `docs/agents/` and any other `.md` file still match the code. ADRs replaced by a later decision are marked superseded.
- [ ] `CHANGELOG.md` is left to release-please from now on. If the repo has a hand-written changelog, report it and ask what to do. The usual answer is to keep the history: replace any `## Unreleased` heading with one release-please can insert new releases above, such as `## 1.0.0 and earlier (hand-written history)`. release-please inserts above the first heading that starts with `## ` or `### ` followed by a digit, `v` or `[`. Say in the intro that release-please writes the file from now on. Never delete history without asking.

From [Building with AI](https://bexmediastudio.monday.com/docs/18439287632), Steps 3 to 5, and [Versioning and releases](https://bexmediastudio.monday.com/docs/18438794583), Step 2.

- [ ] Planned work, specs and tickets live in GitHub Issues, not in docs. Move old plans, status pages and specs into `docs/archive/`, each with a note at the top saying it is archived, out of date as of the date you moved it, and where the current docs and planned work are. Before archiving, move anything still true and not written elsewhere into the current docs, and turn any backlog into GitHub issues labelled `needs-triage`.
- [ ] Every lasting decision is an ADR in `docs/adr/`. Move decisions written inside other docs (often an architecture doc) into one ADR each, keeping their text, and link to them from where they were. A decision replaced later is its own ADR, marked superseded by the new one.
- [ ] Each fact has one home. `CLAUDE.md` and guides point to the doc that owns a topic rather than copying it.
- [ ] Bugs found while checking the docs become GitHub issues labelled `bug`. Fix them in their own pull requests, not in the checklist's pull request.

## App Store

From [Starting a new repo](https://bexmediastudio.monday.com/docs/18439133662), Step 3, and [Adding an app to the Bexmedia App Store](https://bexmediastudio.monday.com/docs/18439313835), Step 6.

- [ ] If the repo is for a tool, the tool's App Store row links to the repo.
- [ ] Check the row's subitems (requests, feedback and problems) against the code. For any that are done, tick **Implemented** and fill in **Version / Date Added**. List the rest in one GitHub issue to work through with `/grill-with-docs`, with what the code does now for each.
