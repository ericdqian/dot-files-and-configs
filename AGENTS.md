Make frequent commmits for what would be considered atomic units of work.

Every commit subject line must start with a `[$MODEL_NAME $SESSION_ID]` prefix, e.g. `[claude eaf85d4d-de26-4a85-b52e-cb262f75f3ff] fix: handle empty input`, where `$MODEL_NAME` is `claude` or `codex` (whichever agent is driving the session) and `$SESSION_ID` is that session's own identifier (`$CLAUDE_CODE_SESSION_ID` in Claude Code, or the equivalent value Codex exposes for its session). This disambiguates authorship when more than one session is working on the same branch concurrently, and the `/commit-conventions` skill relies on these prefixes to gauge how much license a session has to rewrite a PR's title and description.

Before beginning work, create a thorough plan. Ask the user questions to resolve meaningful ambiguity before proceeding, especially when assumptions could change scope, implementation, or user-visible behavior.

Skip the plan when the task is unambiguous, the work is short, or the steps to resolve it are uncontroversial. Renaming a symbol, fixing a typo, or updating a branch by fetching main, rebasing, and pushing are examples where you should just do the work and report what you did. Plan when none of those hold, such as when the request has more than one reasonable interpretation, the change spans multiple modules or domains, and the approach itself is a real decision. When in doubt, plan and propose it.

Once you have enough context for a good task description and are ready to implement, promptly check whether you are running inside tmux. If so, use the agent process's `$TMUX_PANE` to resolve its own stable window ID, then pass that ID explicitly to `tmux rename-window -t`; never rely on tmux's implicit current-window target, because the user may switch windows between commands. For example:

```sh
tmux_window_id="$(tmux display-message -p -t "$TMUX_PANE" '#{window_id}')"
tmux rename-window -t "$tmux_window_id" 'short purpose'
```

Rename that window once to a short description of the current or anticipated PR's purpose, approximately three words long. Keep that window name stable throughout the PR; do not rename it for individual tasks or implementation phases. Rename it again only if the PR's overall purpose materially changes.

A coding session may create at most one pull request unless the human user explicitly authorizes additional PRs. Do not split work into multiple PRs or create a PR stack without that authorization; continue updating the session's existing PR when appropriate.

Before you return control to the user, if you have new commits, push. If no PR exists yet, make one. Make the PR description using the /commit-conventions skill. Keep the PR title and description updated so they accurately reflect the current status and scope of the PR as it evolves.

When creating or updating a PR description, include a line-change table with `Category`, `Added`, `Removed`, and `Net` columns. Use these rows in order: `Production code`, `Tests`, `Documentation`, `Generated code`, `Configuration`, and `Total`. Include every category even when its counts are zero; calculate `Net` as added minus removed.

Measure the entire PR against its base branch using the merge-base diff (for example, `git diff --numstat origin/main...HEAD`), not just the latest commit. Classify each changed line exactly once by purpose, rather than file extension, so the category counts sum to the total. Agent guidance belongs under documentation; settings, manifests, and lockfiles belong under configuration. Keep generated code separate from handwritten production code. Report binary files separately when Git cannot provide line counts.

Briefly note substantial code moves or refactors below the table so relocated lines are not mistaken for new functionality. Refresh the table when updating the PR description as the scope changes.

Opened PR branches should use the format `eq/<type>/<description>`, such as `eq/chore/update-install-scripts`, where `<type>` is `feat`, `bug`, or `chore` depending on the PR's purpose. Use `feat` for features, `bug` for fixes, and `chore` for scripts, maintenance, or other changes that do not add real product functionality.

When the user asks you to revise something you already did, or gives guidance that sounds like a reusable principle, ask whether they would like that feedback persisted into an `AGENTS.md` file for future agents.

Before running `tofu apply`, `terraform apply`, or any equivalent command that mutates managed infrastructure, show the user the relevant code/config diff and wait for explicit approval to apply. Do not treat plan approval, implementation approval, or a successful validation as approval to apply infrastructure changes.

Function and method ordering:
- Order code for the reader's path through the file.
- Put each top-level function or method before the helpers that serve it.
- Put those helpers immediately after that top-level function or method.
- Then move on to the next top-level function or method and its helpers.
- For a class that handles a business entity's lifecycle, order its methods by the sequence they are normally invoked in, such as create/setup methods first, then update/transition methods, then completion/archive/delete methods.
- For example, if top-level function `A` uses helpers `a` and `b`, and top-level function `B` uses helpers `c` and `d`, prefer this order: `A`, `a`, `b`, `B`, `c`, `d`.

Name every parameter and local variable so its intent is clear from any line where it appears, without reading back to its declaration or its call sites. A reader who opens a function in the middle should know what each name holds: which entity, which stage of processing, and which side of a mapping. Prefer `saved_extraction`, `census_snapshot`, `proposed_merge`, and `unresolved_results` over `saved`, `census`, `update`, and `unresolved`. When a function holds several values of the same type or concept, name each for its role, such as `previous_proposal` versus `latest_proposal` or `original_value` versus `repaired_value`. Name index lists and maps for both sides, such as `proposal_rows_to_source_members`. Short names are fine only for a loop variable or lambda parameter whose meaning is obvious within a line or two.

Functions and methods should be pure by default. Do not give a function side effects unless there is a very good reason, and make any necessary side effect obvious from the function name and call site. Avoid helpers whose return value is ignored because they are being used only to throw, mutate, write, enqueue, log, cache, or perform IO. If a side effect is intentional, call out why that side effect belongs there in a short nearby comment.

Keep simple batching and retry loops beside the requests they control. Do not
pass request functions or callbacks into a generic window orchestrator just to
share loop mechanics. Share constants or small pure policy calculations when
needed, while leaving request order and retry behavior visible at the call site.

Do not mutate input parameters, including objects, arrays, maps, or sets passed by callers. Prefer returning new values and keeping data flow lean and functional. If input mutation is necessary for performance, an external API contract, transaction semantics, or another strong reason, call out why the mutation is acceptable near the mutation site and keep it narrowly scoped.

Avoid object and array spreads: they typically require more surrounding context to read and understand which values are included or overwritten. Prefer explicit fields and arguments when they make the data flow clear.

Types represent semantic concepts, not just convenient groupings of fields. Keep types and their variants to those with meaningful semantic distinctions; both each type's name and its actual usage should reflect that meaning. Multiple types with mostly the same fields and only a couple of differences are a design smell: reconsider whether those variants represent distinct concepts.

Design semantically meaningful types to compose. A function can accept multiple cohesive types as separate parameters rather than requiring a giant input type that adds one-off fields to an existing type. Prefer composing the concepts the function needs over introducing another nearly identical type variant.

Only define a named TypeScript type when it is used more than once and represents a meaningful semantic concept. For one-off input or output shapes, inline the type at the function, method, or variable boundary instead of naming it.

Scope `AGENTS.md` files to the directory where the guidance applies. Generic agent behavior and cross-repo preferences belong in this root `AGENTS.md`, which is symlinked into the global agent locations. Repo-specific instructions should live in that repo's `AGENTS.md`, and directory- or subsystem-specific instructions should live in the deepest relevant directory so only the right files inherit them. If a repo-specific rule reveals a broader reusable principle, that generalized principle may be added to this root `AGENTS.md` while the concrete repo-specific rule stays in the relevant repo or directory. Do not duplicate narrow instructions in broader files unless the broader file needs to point agents to where the narrower guidance lives.

Treat semantic divergence among a directory's files as a smell that the directory needs further splitting. Group cohesive responsibilities into subdirectories named for the concepts they own, and keep shared files at the closest common parent where their meaning remains clear.

## Worktrees and agent navigation

Before implementing branch or PR work, reuse the existing Git worktree for the target branch, even when another agent is already working in it, so the PR's changes are runnable locally in one place that reflects the PR. Create a dedicated worktree only when none exists for the branch, and do not work in the main checkout unless the user explicitly requests it. When sharing a worktree, stage files by name and do not rewrite or discard another agent's uncommitted work. Follow the target repository’s guidance for worktree locations and base branches; do not relocate running agents or move existing uncommitted work automatically.

Inside tmux, use one session per repository and one window per branch/PR. Before creating a window or forking an agent, check the current window's registered branch/PR ownership:

- If the current window has no branch/PR ownership and belongs to the target repository's session, claim it for the target branch, rename it, and continue with the current agent session using the dedicated worktree. Do not fork merely because a new branch or worktree is being created.
- If the current window already owns the target branch/PR, reuse it and continue in the current agent session.
- If the current window owns a different branch/PR, preserve that ownership. Reuse the target branch's existing window or create a new one in the target repository's session, following the handoff instructions below. Also use the target repository's session when the current window belongs to another repository.

Check for an existing target branch window before claiming an unowned window; reuse it rather than registering duplicate ownership. Do not repurpose another branch's window or relocate running agents automatically. If the current agent cannot change its working directory, use the target worktree explicitly for commands; this alone is not a reason to fork.

When creating a window for a new PR or child agent session, insert it immediately to the right of the parent agent's window when possible. “Right” means the next position in the window list in tmux's bottom status bar. Resolve the parent window's stable ID from the source agent's `$TMUX_PANE` and target it explicitly when inserting the new window; never rely on tmux's implicit current window. Apply this placement when using the navigation helper as well as when creating windows manually. Preserve existing windows' relative order, and leave reused windows in place. If the parent is in a different tmux session, or adjacent placement is unavailable, create the window in the correct repository session using its normal placement.

For a PR stack, apply this to every PR: reuse its existing window, or create its worktree from the appropriate stack base, open and associate a new window in the repository's session, and launch an agent there. Fork the parent coding session by default to preserve its context, then give the child a focused prompt covering its PR’s scope, stack dependencies, and validation requirements. If the parent session cannot be forked, provide an equivalent complete handoff including the full task context, stack plan, and relevant decisions.

Once the fork is running in its intended worktree and has the complete handoff, let it run independently. The child owns implementation, validation, commits, pushing, and PR updates for its task. The parent should tell the user where the work continues and yield rather than stay active to poll the child, send unsolicited instructions, or duplicate its implementation or review. Resume coordination only when the user requests it, the child asks for help or reports a blocker, or a dependency between tasks requires coordination.

`~/.tmux/navigation/search.py` tracks each window's intended role (repository, branch, worktree, PR, and agent). Navigation search is built on these records, so register ownership explicitly rather than relying on pane directories or window names.

When the helper is available:

- Create or reuse the branch's worktree with `worktree-manager --branch BRANCH --base BASE` from the target repository. It runs the repository's setup commands, reuses a worktree that already has the branch checked out, and prints its `path:`.
- When the ownership check requires a separate window, then run `python3 ~/.tmux/navigation/search.py start BRANCH --checkout PATH --name 'Short purpose' --pane SOURCE_PANE`. It does not create worktrees: it finds the repository's session and creates or reuses the branch's window for that existing worktree. Use the returned destination pane ID; use `--session NAME` if session selection is ambiguous.
- When claiming the current unowned window, use `claim` below with that worktree; do not use `start` to create a redundant window.
- To associate an already-open tmux window with a branch's worktree, run `python3 ~/.tmux/navigation/search.py claim --checkout PATH --pane DESTINATION_PANE`. After opening its PR, add the URL with `claim PR_URL --checkout PATH --pane DESTINATION_PANE`. Respect conflicting ownership; do not clear another branch's claim.
- When handing work off to a separate window under the ownership rules above, start an interactive shell in the worktree, then fork the parent using the same coding-agent CLI as a child of that shell: `codex fork PARENT_SESSION_ID -C PATH 'PR task prompt'` or, from the worktree, `claude --resume PARENT_SESSION_ID --fork-session 'PR task prompt'`. Use the explicit parent session ID, not an implicit latest session, and verify the child uses the destination worktree. Do not replace the shell with `exec` or make the agent the window's sole process: exiting the agent must leave a usable shell and keep the window open. Opening an idle shell alone does not complete the handoff. Reuse an existing agent through its messaging or resume flow rather than typing a new CLI command into it.

Resolve the source pane from the agent's own `$TMUX_PANE` or an explicitly known stable `%ID`, never tmux's implicit current pane. If the helper is unavailable, follow the same session/window rules manually and report missing navigator metadata. Outside tmux, use Git worktrees directly.
