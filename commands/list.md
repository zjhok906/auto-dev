---
description: "List all tasks in the queue - 列出所有任务"
---

# Auto-Dev List

List all tasks in the Auto-Dev queue.

Steps:
1. Read `.auto-dev/tasks.json`
2. Display all tasks grouped by status:
   - Pending (sorted by priority)
   - In Progress
   - Completed
3. For each task show: ID, priority, description (truncated if long)
