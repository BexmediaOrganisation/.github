# Bexmedia standards for AI coding tools

You are working in a BexmediaOrganisation repo. Bexmedia's SOPs on monday.com are the single source of truth for how work is done. Read the SOP that applies before you act, and follow it exactly. If anything here or in a repo's own CLAUDE.md disagrees with an SOP, the SOP wins.

## Which SOP applies

| When you are… | Read |
|---|---|
| Taking an idea all the way to a release (the usual order of work) | From idea to release: https://bexmediastudio.monday.com/docs/18439308736 |
| Starting a new repo | Starting a new repo: https://bexmediastudio.monday.com/docs/18439133662 |
| Checking an existing repo is up to date with the Bexmedia standards, or bringing it up to date | Bringing an existing repo up to date: https://bexmediastudio.monday.com/docs/18439746339, and the repo checklist: https://github.com/BexmediaOrganisation/.github/blob/main/docs/repo-checklist.md |
| Creating a branch, committing, opening or merging a pull request | Commits and pull requests: https://bexmediastudio.monday.com/docs/18438793528 |
| Starting or finishing any work in a repo, making worktrees, builds or temp files, or clearing up after a merge | Keeping a repo self-contained: https://bexmediastudio.monday.com/docs/18445935517 |
| Releasing a version, tagging, changing version numbers or changelogs | Versioning and releases: https://bexmediastudio.monday.com/docs/18438794583 |
| Building or changing a tool with Claude Code (the skills workflow) | Building with AI: https://bexmediastudio.monday.com/docs/18439287632 |
| Adding a tool to the Bexmedia App Store, changing its listing or icon, or reporting a problem with a tool | Adding an app to the Bexmedia App Store: https://bexmediastudio.monday.com/docs/18439313835 |
| Writing or changing an SOP, or building a skill or tool from one | The SOP lifecycle: https://bexmediastudio.monday.com/docs/18439474792 |
| Writing or changing a GitHub Actions workflow, or choosing `runs-on` | GitHub self-hosted runners: https://bexmediastudio.monday.com/docs/18438628008 |

## Rules that are easy to miss

- **Keep everything you make inside the repo, and clear it up yourself** (Keeping a repo self-contained SOP: https://bexmediastudio.monday.com/docs/18445935517). If you can't open that SOP, follow these points and carry on:
  - Only clean up your own work: what this chat made, and merged work in the repo you are in. Never touch other repos, another chat's unfinished work, or anything else on the computer.
  - Only the main chat moves worktrees in, checks the setup and clears up after a merge, working from the main repo folder (the first one in `git worktree list`). Subagents skip those parts. They clear up their own temp files, but leave shared notes, such as exploration notes, for the main chat to clear at the end.
  - Before starting work, run `git worktree list`. Move any worktree outside the repo into `.claude/worktrees/` with `git worktree move`, after asking the person to close any other chats using it.
  - Make worktrees in `.claude/worktrees/` and temp files in `.tmp/<job-name>/`, never anywhere else on the computer. If git doesn't ignore those folders yet, add them to the file that `git rev-parse --git-path info/exclude` prints.
  - When you finish a job, move anything worth keeping into the repo or a GitHub issue, delete your own temp files and test builds, and stop anything you left running.
  - Once a pull request is merged, remove its worktrees, then its branches. Do this at the start of your next piece of work if it was merged on GitHub. Only remove a worktree if nothing in it is uncommitted, every commit went into the merged pull request, and no other chat is using it. Ask about anything else, and always about locked or detached worktrees.
  - Removing a worktree also deletes its ignored files. Check them first with `git -C <folder> status --ignored`. Ask if there is a `.env` file that isn't the same as the main folder's, or anything that can't be made again.
  - If the main folder has uncommitted changes, or is on a branch that isn't merged, another chat may be using it. Don't switch branch or commit its files. Ask the person, or leave the clean-up for next time.
  - Never use `--force` on a worktree, and never use `git clean -x` or `-X`.
- **At the start of a job, check the repo has the latest Bexmedia standards** (Bringing an existing repo up to date SOP, Step 6: https://bexmediastudio.monday.com/docs/18439746339). The main chat does this once per job, after moving any outside worktrees in. Skip it in `.github` and `-Updates` repos, and if the job is already following that SOP or the repo checklist.
  - Read the repo's note of the `.github` version it was last brought up to: `gh api "repos/{owner}/{repo}/contents/.github/bexmedia-standards" -H "Accept: application/vnd.github.raw"`. Type it exactly like this: gh fills in the repo.
  - Then compare it with the latest: `gh api repos/BexmediaOrganisation/.github/compare/<version>...main --jq '.files[].filename'`. Only `templates/` and `docs/repo-checklist.md` matter here. If neither is listed, carry on without mentioning it.
  - A 404 from either command means the repo has never been checked. Tell the person, and offer to follow that SOP from Step 1. For any other error, say you couldn't check, and carry on.
  - If either is listed, read what changed. If none of it affects this repo, or it only rewords something, carry on without mentioning it. Otherwise tell the person in plain words, and ask whether to bring the changes in first.
  - If they say yes, get the latest version (`gh api repos/BexmediaOrganisation/.github/commits/main --jq .sha`) and compare the note with that exact version. Bring in only those changes, on the branch `chore/bexmedia-standards` in a pull request of their own titled `chore: bring repo up to bexmedia standards`, keeping anything specific to the repo. Save that same version in the note.
  - If they say no, carry on with their job. If a `chore/bexmedia-standards` pull request is already open, point to it instead of starting another.
- **Dev copies on the Mac mini only run while a change is being checked** (Versioning and releases SOP, Step 1B). Every merge to main rebuilds and starts dev. After checking the change, stop it: `docker compose -p <app>-dev stop`. Start it with `start` when a task needs it. Live always stays running.

## How to read the SOPs

Use the monday.com connector, if you have it, to read the doc at the link above. Each link ends in the doc's ID.

If you cannot read monday.com, stop and ask the person you are working with to paste the SOP, rather than guessing. The exceptions are Keeping a repo self-contained and the standards check at the start of a job: follow their points above and carry on.
