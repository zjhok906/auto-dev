---
description: "Show Auto-Dev task queue status - 显示任务队列状态"
---

# Auto-Dev Status

Display the current status of the Auto-Dev task queue.

Steps:
1. Read `.auto-dev/tasks.json`
2. Read `.auto-dev/progress.txt` for recent activity
3. Display summary:
   - Total tasks count
   - Pending tasks count
   - In-progress task (if any)
   - Completed tasks count
4. List pending tasks with IDs and priorities
5. Show current/last activity from progress.txt
