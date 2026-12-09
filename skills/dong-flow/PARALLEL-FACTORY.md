# Parallel Factory Mode (Stage 4 Reference)

Loaded only when Stage 4's 4-Gate Check approves a parallel batch of 2+ disjoint frontier tickets in a Git repo.

## 1. Batching and isolated worktrees (cap 2–4)

- Limit concurrent workers to **2–4** (hard cap 4 to protect rate/token budgets).
- Spawn each worker in its own **isolated Git worktree and branch** (e.g., subagent `workspace="share"`/`"branch"` or Orca worktree worker).
- Every worker brief MUST include:
  1. The ticket file path, spec path, and exact acceptance criteria.
  2. Its exclusive **`write-scope`** (allowed directories/files) and the **shared-file escape hatch** rule below.
  3. Exact verification commands to pass inside its worktree (typecheck + targeted tests) before reporting done.
- Mark every dispatched ticket `Status: in-progress (<branch>, <worker>)` in its ledger file before waiting.

## 2. Shared-file escape hatch

If a worker discovers mid-task that it must edit a shared file outside its `write-scope` (such as `package.json`, shared types, global styles/tokens, or an app entrypoint):

- The worker leaves the shared file untouched, commits or shelves nothing broken, and reports `blocked: shared file needed (<path>, <reason>)` immediately.
- The coordinator marks that ticket `blocked`, lets the other independent workers finish, and resolves the shared change **serially** in the next round.

## 3. Watchdog and failure cap

- Track active workers for stalls, crashes, or repeated failures.
- If a worker stalls or fails the same test/check **3 consecutive times**, terminate it cleanly and spawn at most **1** fresh replacement worker starting from the ledger state.
- If the replacement also fails or stalls, terminate it, mark the ticket `Status: blocked (<error summary>)`, stop retrying, and escalate to the user after the round's passing branches land.

## 4. Sequential merge queue (Refinery) and rollback isolation

Never merge parallel branches simultaneously. Integrate completed worker branches onto the integration branch **one at a time**:

1. Rebase or merge the worker branch onto current integration `HEAD`.
2. Run typecheck and the test suite.
3. On merge conflict or test failure, run at most **2** focused repair attempts (via a repair worker or coordinator).
4. If still failing after 2 attempts: abort/reset cleanly (`git merge --abort` or reset to pre-merge `HEAD`) so the integration branch stays green, mark that ticket `Status: blocked (merge/test failure)`, and **continue merging the remaining passing branches first**.
5. Once passing branches are merged, mark each `Status: merged (<commit-sha>)`. Re-run any `blocked` tickets serially at the end (or escalate if they hit the retry cap).

## 5. Round cleanup

After every parallel round (before the next round or Stage 5):

- Remove merged temporary worktrees and delete merged worker branches (`git worktree remove` / `git worktree prune` / `git branch -d`).
- Stop any temporary dev or test servers started by workers.
- Confirm `git status` is clean on the integration branch.
