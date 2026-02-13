---
description: "Execute next pending task - 执行下一个待处理任务"
---

# Auto-Dev Next

Execute the next pending task from the queue.

Steps:
1. Read `.auto-dev/tasks.json`
2. Select highest priority pending task
3. Update task status to `in_progress`
4. Save tasks.json
5. Execute the task according to its description
6. Test and verify the implementation
7. Git commit changes with descriptive message
8. Update task status to `completed`
9. Log progress to `.auto-dev/progress.txt`
10. Output completion summary

Rules:
- Only process ONE task per invocation
- Code must remain in working state
- Always test before marking complete
- Always commit after completion
