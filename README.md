# Auto-Dev Plugin for Claude Code

Auto-Dev 是一个基于 Anthropic 论文《Effective Harnesses for Long-Running Agents》构建的自动开发系统插件。

## 功能

- **任务队列管理**: 创建、管理和跟踪开发任务
- **自动执行**: 按优先级自动执行待处理任务
- **进度追踪**: 记录所有开发进度
- **Git 集成**: 每个任务完成后自动提交

## 安装

### 方法一：从 GitHub 安装（推荐）

```bash
# 在 Claude Code 中运行
/plugin install https://github.com/你的用户名/auto-dev.git
```

### 方法二：从 marketplace 安装

如果你已经添加了包含此插件的 marketplace：

```bash
/plugin install auto-dev@marketplace-name
```

## 命令

| 命令 | 描述 |
|------|------|
| `/init` | 在当前项目初始化 Auto-Dev 系统 |
| `/add <任务描述>` | 添加新任务到队列 |
| `/status` | 显示任务队列状态 |
| `/list` | 列出所有任务 |
| `/next` | 执行下一个待处理任务 |

## 使用流程

1. 在项目目录中运行 `/init` 初始化系统
2. 使用 `/add <描述>` 添加开发任务
3. 使用 `/next` 执行任务
4. 使用 `/status` 查看进度

## 目录结构

初始化后会创建：

```
项目目录/
├── .auto-dev/
│   ├── tasks.json    # 任务队列
│   ├── progress.txt  # 进度日志
│   └── config.json   # 配置文件
```

## 任务格式

```json
{
  "id": 1,
  "priority": "high",
  "category": "feature",
  "description": "任务描述",
  "status": "pending",
  "steps": [],
  "notes": ""
}
```

## 许可证

MIT License
