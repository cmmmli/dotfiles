---
name: bye
description: Check whether it is safe to end the current session without losing anything.
disable-model-invocation: true
---

Answer: is it safe to end this session right now? Check, don't change anything.

1. Git (every repo/worktree touched this session): uncommitted changes, untracked files, stashes, unpushed commits, open PR not yet created.
2. Running work: background Bash tasks, Monitors, subagents/workflows, dev servers or other processes started this session.
3. Promises: anything I said I would do, or the user asked for, that is not done yet.
4. Context-only knowledge: findings, decisions, or debugging state that exist only in this conversation.

Output a verdict first — ✅ safe / ⚠️ safe after X / ❌ not safe — then only the items that need action.
For (4), suggest where each item should be persisted (memory, commit message, PR/issue, a file in the repo).
