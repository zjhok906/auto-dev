# AI全自动开发系统 - 使用指南

## 系统概述

本系统基于 Anthropic 论文《Effective Harnesses for Long-Running Agents》构建，实现了：
- ✅ 无限循环执行
- ✅ 跨会话记忆保持
- ✅ 增量任务处理
- ✅ 自动 Git 提交
- ✅ 端到端测试验证

## 快速开始

### 1. 启动系统

双击运行：
```
E:\opcode-enhanced\auto-dev\auto-loop.bat
```

或在 PowerShell 中：
```powershell
cd E:\opcode-enhanced\auto-dev
.\auto-loop.ps1
```

### 2. 系统会显示当前任务，并提示你在另一个终端执行 Claude Code

### 3. 在新终端中执行：
```bash
cd E:\opcode-enhanced\auto-dev
claude
```

### 4. 将系统生成的提示词粘贴给 Claude

### 5. 完成后按 Enter 继续下一次迭代

## 文件说明

| 文件 | 用途 |
|------|------|
| `tasks.json` | 任务队列 - 添加/管理任务 |
| `progress.txt` | 工作日志 - 自动记录进度 |
| `feature_list.json` | 功能列表 - 端到端测试 |
| `CLAUDE.md` | AI指令模板 - 定义AI行为 |
| `auto-loop.ps1` | 核心循环脚本 |

## 添加新任务

编辑 `tasks.json`：

```json
{
  "id": 3,
  "priority": "high",
  "category": "feature",
  "description": "实现用户登录功能",
  "steps": [
    "创建登录页面组件",
    "实现表单验证",
    "连接后端API",
    "添加错误处理",
    "测试登录流程"
  ],
  "status": "pending",
  "assignedAt": null,
  "completedAt": null,
  "notes": ""
}
```

### 优先级说明
- `critical` - 必须立即完成
- `high` - 高优先级
- `medium` - 中等优先级
- `low` - 低优先级

### 类别说明
- `setup` - 环境设置
- `feature` - 新功能
- `bugfix` - 修复bug
- `refactor` - 代码重构
- `test` - 测试相关
- `docs` - 文档

## 添加功能测试

编辑 `feature_list.json`：

```json
{
  "id": "F004",
  "category": "auth",
  "description": "用户可以使用邮箱密码登录",
  "steps": [
    "打开登录页面",
    "输入有效邮箱",
    "输入正确密码",
    "点击登录按钮",
    "验证跳转到首页",
    "验证用户信息显示正确"
  ],
  "passes": false,
  "priority": "critical"
}
```

**重要规则**：只修改 `passes` 字段，不要删除或编辑测试步骤！

## 工作流程图

```
┌────────────────────────────────────────────────────────────┐
│                    AI 自动开发流程                          │
├────────────────────────────────────────────────────────────┤
│                                                            │
│  ┌─────────┐    ┌─────────┐    ┌─────────┐               │
│  │ 读取    │───>│ 获取    │───>│ 执行    │               │
│  │ 上下文  │    │ 任务    │    │ 任务    │               │
│  └─────────┘    └─────────┘    └────┬────┘               │
│                                      │                     │
│                                      v                     │
│  ┌─────────┐    ┌─────────┐    ┌─────────┐               │
│  │ 循环    │<───│ Git     │<───│ 更新    │               │
│  │ 继续    │    │ 提交    │    │ 日志    │               │
│  └─────────┘    └─────────┘    └─────────┘               │
│                                                            │
└────────────────────────────────────────────────────────────┘
```

## 核心原则（来自 Anthropic 论文）

### 1. 增量进度 (Incremental Progress)
- 每次只处理一个小任务
- 不要试图一次性完成大功能
- 避免上下文溢出

### 2. 清洁状态 (Clean State)
- 每次会话结束时代码必须可运行
- 没有遗留的明显 bug
- 代码整洁、有文档

### 3. 功能列表 (Feature List)
- 使用 JSON 格式存储测试用例
- 只允许修改 `passes` 字段
- 禁止删除测试步骤

### 4. 上下文恢复 (Context Recovery)
- 通过 `progress.txt` 恢复工作上下文
- 通过 `git log` 了解历史变更
- 每次启动时先验证基本功能

## 常见问题

### Q: 如何暂停系统？
A: 按 `Ctrl+C` 或在提示时按 `Ctrl+C`

### Q: 如何恢复中断的任务？
A: 重新运行 `auto-loop.bat`，系统会自动从上次中断处继续

### Q: 如何跳过某个任务？
A: 编辑 `tasks.json`，将该任务的 `status` 改为 `skipped`

### Q: 如何查看所有已完成的任务？
A: 查看 `progress.txt` 或运行：
```bash
git log --oneline
```

### Q: 如何回滚错误？
A:
```bash
git log --oneline -10  # 查看最近提交
git reset --hard <commit-hash>  # 回滚到指定提交
```

## 配合 claude-mem 使用

本系统与 claude-mem 记忆系统集成，自动保存跨会话记忆：

1. 访问 http://localhost:37777 查看记忆流
2. 搜索历史记忆：使用 `/mem-search` 技能
3. 手动保存记忆：使用 `save_memory` 工具

## 示例：构建一个完整项目

### 第一步：定义需求
在 `requirements.txt` 中写入需求描述

### 第二步：添加初始任务
```json
{
  "id": 1,
  "priority": "critical",
  "category": "setup",
  "description": "初始化项目结构",
  "steps": [
    "创建项目目录",
    "初始化 package.json",
    "安装基础依赖",
    "创建基础配置文件"
  ],
  "status": "pending"
}
```

### 第三步：运行系统
```powershell
.\auto-loop.ps1
```

### 第四步：在另一个终端执行 Claude Code
```bash
claude
```

### 第五步：持续迭代
系统会自动：
- 完成任务
- 更新日志
- Git 提交
- 进入下一个任务

## 进阶配置

### 修改迭代间隔
编辑 `auto-loop.ps1`：
```powershell
param(
    [int]$DelaySeconds = 10,  # 改为你想要的秒数
    ...
)
```

### 禁用自动提交
```powershell
.\auto-loop.ps1 -AutoCommit:$false
```

### 限制迭代次数
```powershell
.\auto-loop.ps1 -MaxIterations 10
```

---

**祝你使用愉快！有问题随时查看 `progress.txt` 或 `git log`。**
