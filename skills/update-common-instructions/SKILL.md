---
name: update-common-instructions
description: Use only when the user explicitly asks to update the shared instructions or skills in the repository containing this loaded skill.
---

# Update Common Instructions

Update the user's shared Copilot instructions and skills safely. These files affect
agents across repositories, so every change requires explicit user direction,
careful scoping, and approval before files are written or changes are published.

## Activation Rule

Use this skill only when the user explicitly asks to change the common instructions
repository containing this skill. Never update this repository proactively, as a
side effect of another task, or merely because an improvement seems useful.

## Locate the Repository

Determine the repository location from the loaded `update-common-instructions`
skill:

1. Inspect the Copilot environment or loaded skill metadata for the filesystem path
   of this skill's `SKILL.md`.
2. The skill entry in the global Copilot skills location may be a symlink. If the
   skill file or its containing directory is a symlink, follow the complete symlink
   chain to the final target.
3. Use the Git repository containing the resolved `SKILL.md` as the common
   instructions repository.
4. Verify that the resolved path is inside that repository before making any
   changes.

Never guess the repository location, broadly search the filesystem for it, or use a
hardcoded fallback. If the exact loaded source path is unavailable or ambiguous,
stop and ask the user for the checkout location.

Never display, copy, persist, or modify the authentication method used by the repository.

## Non-Negotiable Safety Rules

- Never make changes on `main`.
- Never commit or push changes from `main`.
- Create a new branch dedicated to the specific requested instructions or skills
  update.
- Start the branch from the latest `origin/main`.
- Require a clean worktree before creating the branch.
- Never stash, discard, overwrite, or include unrelated changes. If the worktree is
  not clean, stop and tell the user what must be resolved.
- Do not write any proposed change until the user has reviewed and approved it.
- Do not commit or push until the user has reviewed the resulting diff and approved
  committing and pushing it.
- Push the branch only. Do not create, merge, or finish a pull request; the user will
  handle the PR process.

## Content Scope

Treat all instructions and skills in this repository as shared across repositories.

- Keep updates repository-agnostic and feature-agnostic by default.
- Do not add repository-specific, feature-specific, incident-specific, or
  task-specific information unless the user explicitly requests it.
- When explicitly requested scoped information is added, clearly state which
  repositories or features it applies to.
- Place scoping language where agents will encounter it before applying the
  specialized guidance.
- Do not generalize scoped guidance beyond the repositories or features named by the
  user.

## Workflow

### 1. Confirm the Request

Identify the exact instructions or skills the user wants changed. Resolve only
ambiguity that could materially change the requested behavior. Do not broaden the
request.

### 2. Prepare a Clean Branch

In the resolved common instructions repository:

1. Confirm the repository and `origin` remote are the expected repository.
2. Confirm the current worktree is clean.
3. Fetch `origin`.
4. Create a descriptive, task-specific branch from the latest `origin/main`.
5. Confirm the checked-out branch is not `main` before proceeding.

Choose a branch name that describes only this update, such as:

```text
update-<instruction-or-skill>
```

If any preparation check fails, stop without changing files and explain the
problem.

### 3. Inspect Existing Guidance

Read the relevant instructions, skills, and repository conventions. Check for
overlap, contradictions, and the correct file to update. Prefer updating an
existing instruction or skill when that is clearer than creating duplicate
guidance.

### 4. Propose Changes and Obtain Approval

Before writing files:

1. Describe the files that would change.
2. Present the proposed content or a precise patch-level description.
3. Identify any repository-specific or feature-specific content and its explicit
   scope.
4. Ask the user to approve the proposal.

Do not write files unless the user approves. If the user requests revisions, update
the proposal and ask again before writing.

### 5. Apply and Review

After approval:

1. Make only the approved changes.
2. Review the complete diff for correctness, clarity, and unintended scope.
3. Verify that no unrelated files or changes are included.
4. Show or summarize the resulting diff for the user.

If the implementation must differ materially from the approved proposal, stop and
obtain approval for the revised proposal before writing that difference.

### 6. Obtain Publication Approval

Ask the user for a second confirmation that explicitly authorizes both:

- committing the reviewed changes; and
- pushing the task-specific branch to GitHub.

Do not commit or push before receiving this confirmation.

### 7. Commit and Push

After publication approval:

1. Commit only the approved files with a concise, descriptive commit message.
2. Push the task-specific branch to `origin`.
3. Report the branch name, commit, and pushed remote branch.
4. Leave pull request creation, review, merging, and cleanup to the user.

## Stop Conditions

Stop and request user direction rather than proceeding when:

- the worktree is dirty;
- the repository or remote is unexpected;
- the requested change conflicts with existing shared guidance;
- the scope is unclear and could leak repository-specific guidance into general
  instructions;
- the agent is on `main` after branch preparation;
- the proposed or resulting changes have not received the required approval; or
- committing or pushing would include anything outside the approved diff.
