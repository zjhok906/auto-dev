---
description: "Add a new task to the Auto-Dev queue - 添加新任务到队列"
argument-hint: "task description"
---

# Auto-Dev Add

Add a new task to the Auto-Dev task queue.

Parse the user's task description and create a structured task entry.

Steps:
1. Read `.auto-dev/tasks.json`
2. Parse the task description from argument
3. Create task object:
   ```json
   {
     "id": <next available id>,
     "priority": "normal",
     "category": "feature",
     "description": "<user description>",
     "steps": [],
     "status": "pending",
     "created": "<datetime>",
     "notes": ""
   }
   ```
4. Append to tasks array
5. Save updated tasks.json
6. Output task confirmation with ID
