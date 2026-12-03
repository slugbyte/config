---
description: Rewrite the last commit message with git
argument-hint: [message]
---
Goal: rewrite the message of the last commit without changing its contents.

Workflow:
1. Run `git log -1 --stat` to review the last commit.
2. Check whether it is already pushed: `git branch -r --contains HEAD`. If any remote branch contains it, stop and ask before rewriting, because amending a pushed commit needs a force push.
3. Determine the message from: $ARGUMENTS
   - If a message was provided, use it unless it needs light cleanup to match project conventions.
   - If no message was provided, write one from the commit's changes.
   - Follow this format:
     - short title under 50 chars
     - blank line
     - markdown bullet list body
4. Run `git commit --amend --only -m "<message>"`. `--only` with no paths keeps staged work out of the commit, so only the message changes.
5. Do not push.

Output:
- Keep it brief.
- Show the final message.
