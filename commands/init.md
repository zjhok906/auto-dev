---
description: "Initialize Auto-Dev system in current project - 初始化自动开发系统"
disable-model-invocation: false
---

# Auto-Dev Init

Initialize the Auto-Dev automatic development system in the current project directory.

Execute the following steps:

1. Run `pwd` to confirm current working directory
2. Create `.auto-dev/` directory if not exists
3. Create `tasks.json` with initial structure:
   ```json
   {
     "tasks": [],
     "created": "<current datetime>",
     "project": "<project name>"
   }
   ```
4. Create `progress.txt` with header
5. Create `config.json` with default settings
6. Output confirmation message with directory structure

After initialization, the user can use:
- `/add` to add tasks
- `/status` to view current status
- `/next` to execute next task
