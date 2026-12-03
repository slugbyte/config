---
description: Commit current work and push it with git
argument-hint: [message]
---
Goal: commit the current worktree and push it.

Workflow:
1. Run `git status` and `git diff HEAD` to review the changes.
2. If there is nothing to commit, say so briefly and stop.
3. Check the changes for secrets, `.env` files, or credentials. If you find any, stop and report.
4. Determine the commit message from: $ARGUMENTS
   - If a message was provided, use it unless it needs light cleanup to match project conventions.
   - If no message was provided, write one from the changes.
   - Follow this format:
     - short title under 50 chars
     - blank line
     - markdown bullet list body
5. Stage everything with `git add -A`, then `git commit` with the final message. Commits are signed by git config; do not pass flags that disable signing.
6. Push the current branch with `git push`. If it has no upstream, use `git push -u origin <branch>`.
7. Do not force push unless I explicitly asked for it.
8. If the commit succeeds but the push fails, report the push failure clearly.

Output:
- Keep it brief.
- Show the final commit message.
- Report commit and push results.
