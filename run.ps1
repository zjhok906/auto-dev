# ============================================
# AI自动开发系统 - 循环执行脚本
# ============================================
# 基于 Anthropic 论文《Effective Harnesses for Long-Running Agents》
# 适配 Windows PowerShell + GLM-5
# ============================================

param(
    [string]$ProjectPath = "E:\opcode-enhanced\auto-dev",
    [int]$MaxIterations = 0,  # 0 = 无限循环
    [int]$DelaySeconds = 5,   # 每次迭代间隔
    [switch]$Verbose
)

$ErrorActionPreference = "Continue"

# 日志函数
function Write-Log {
    param([string]$Message, [string]$Level = "INFO")
    $timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    $logMessage = "[$timestamp] [$Level] $Message"
    Write-Host $logMessage
    if ($Verbose) {
        Add-Content -Path "$ProjectPath\loop.log" -Value $logMessage
    }
}

# 检查环境
function Test-Environment {
    Write-Log "检查运行环境..."

    # 检查 Node.js
    $nodeVersion = node --version 2>$null
    if (-not $nodeVersion) {
        Write-Log "错误: Node.js 未安装" "ERROR"
        return $false
    }
    Write-Log "Node.js 版本: $nodeVersion"

    # 检查 Git
    $gitVersion = git --version 2>$null
    if (-not $gitVersion) {
        Write-Log "错误: Git 未安装" "ERROR"
        return $false
    }
    Write-Log "Git 已安装"

    # 检查 Claude Code
    $claudeVersion = claude --version 2>$null
    if (-not $claudeVersion) {
        Write-Log "警告: Claude Code 未找到，将使用备用方案" "WARN"
    }

    return $true
}

# 初始化项目
function Initialize-Project {
    Write-Log "初始化项目..."

    # 检查必要文件
    $requiredFiles = @("tasks.json", "progress.txt", "CLAUDE.md")
    foreach ($file in $requiredFiles) {
        $filePath = Join-Path $ProjectPath $file
        if (-not (Test-Path $filePath)) {
            Write-Log "创建默认文件: $file"
            switch ($file) {
                "tasks.json" {
                    $defaultTasks = @{
                        project = @{
                            name = "AI自动开发项目"
                            description = "基于Anthropic论文的全自动开发系统"
                            created = (Get-Date -Format "yyyy-MM-dd")
                            model = "GLM-5"
                        }
                        status = @{
                            phase = "initialization"
                            currentTaskIndex = 0
                            totalCompleted = 0
                            lastUpdated = (Get-Date -Format "yyyy-MM-ddTHH:mm:ssZ")
                        }
                        tasks = @()
                        featureList = @()
                        rules = @{
                            maxTasksPerSession = 1
                            requireTestBeforeComplete = $true
                            requireGitCommit = $true
                            requireProgressUpdate = $true
                        }
                    }
                    $defaultTasks | ConvertTo-Json -Depth 10 | Set-Content $filePath
                }
                "progress.txt" {
                    $defaultProgress = @"
# AI自动开发系统 - 进度日志
# 启动时间: $(Get-Date -Format "yyyy-MM-dd HH:mm:ss")

## 进度记录

"@
                    Set-Content -Path $filePath -Value $defaultProgress
                }
                "CLAUDE.md" {
                    # CLAUDE.md 已在外部创建
                }
            }
        }
    }

    # 初始化 Git 仓库
    Push-Location $ProjectPath
    if (-not (Test-Path ".git")) {
        Write-Log "初始化 Git 仓库"
        git init
        git add .
        git commit -m "chore: 初始化AI自动开发系统"
    }
    Pop-Location

    Write-Log "项目初始化完成"
}

# 读取当前任务状态
function Get-CurrentTask {
    $tasksFile = Join-Path $ProjectPath "tasks.json"
    if (Test-Path $tasksFile) {
        $tasks = Get-Content $tasksFile | ConvertFrom-Json
        $pendingTask = $tasks.tasks | Where-Object { $_.status -eq "pending" } | Select-Object -First 1
        return $pendingTask
    }
    return $null
}

# 执行单次开发迭代
function Invoke-DevIteration {
    param([int]$IterationNumber)

    Write-Log "========== 迭代 #$IterationNumber 开始 =========="

    # 1. 读取上下文
    Write-Log "步骤 1: 读取上下文"
    $progressFile = Join-Path $ProjectPath "progress.txt"
    $tasksFile = Join-Path $ProjectPath "tasks.json"

    if (Test-Path $progressFile) {
        $lastLines = Get-Content $progressFile -Tail 20
        Write-Log "最近进度:`n$($lastLines -join "`n")"
    }

    # 2. 获取下一个任务
    Write-Log "步骤 2: 获取下一个任务"
    $currentTask = Get-CurrentTask

    if (-not $currentTask) {
        Write-Log "没有待处理的任务，检查是否需要添加新任务" "WARN"

        # 检查是否有外部需求
        $requirementsFile = Join-Path $ProjectPath "requirements.txt"
        if (Test-Path $requirementsFile) {
            Write-Log "发现新的需求文件，准备处理..."
        } else {
            Write-Log "所有任务已完成！"
            return $false
        }
    } else {
        Write-Log "当前任务: [$($currentTask.id)] $($currentTask.description)"
    }

    # 3. 构建提示词
    Write-Log "步骤 3: 构建AI提示词"

    $claudeMdContent = Get-Content (Join-Path $ProjectPath "CLAUDE.md") -Raw
    $taskPrompt = @"

========================================
自动开发系统指令 - 迭代 #$IterationNumber
========================================

$claudeMdContent

## 当前任务
- 任务ID: $($currentTask.id)
- 描述: $($currentTask.description)
- 优先级: $($currentTask.priority)
- 类别: $($currentTask.category)

## 执行步骤
$($currentTask.steps -join "`n")

## 立即执行
请立即开始执行上述任务，遵循CLAUDE.md中的所有规则。

"@

    # 4. 调用 Claude Code (或使用交互模式)
    Write-Log "步骤 4: 调用AI执行任务"

    # 创建临时提示文件
    $promptFile = Join-Path $ProjectPath ".current_prompt.txt"
    Set-Content -Path $promptFile -Value $taskPrompt

    Write-Log "提示词已写入: $promptFile"
    Write-Log "请在新的终端窗口中运行以下命令来执行任务:"
    Write-Host ""
    Write-Host "  claude --prompt-file `"$promptFile`"" -ForegroundColor Cyan
    Write-Host ""

    # 5. 等待任务完成信号
    Write-Log "等待任务完成信号..."
    Write-Log "任务完成后，请: 1) 更新 tasks.json 2) 更新 progress.txt 3) 提交 Git"
    Write-Log "然后按 Enter 继续下一次迭代..."

    if ($Host.UI.RawUI) {
        Read-Host "按 Enter 继续"
    }

    Write-Log "========== 迭代 #$IterationNumber 结束 =========="
    return $true
}

# 主循环
function Start-MainLoop {
    Write-Log "============================================"
    Write-Log "  AI自动开发系统 - 启动"
    Write-Log "  基于 Anthropic 论文"
    Write-Log "  项目路径: $ProjectPath"
    Write-Log "============================================"

    # 环境检查
    if (-not (Test-Environment)) {
        Write-Log "环境检查失败，退出" "ERROR"
        return
    }

    # 初始化
    Initialize-Project

    # 主循环
    $iteration = 0
    $continue = $true

    while ($continue) {
        $iteration++
        Write-Log "开始迭代 #$iteration"

        try {
            $result = Invoke-DevIteration -IterationNumber $iteration
            if (-not $result) {
                Write-Log "没有更多任务，准备退出"
                $continue = $false
            }
        } catch {
            Write-Log "迭代 #$iteration 发生错误: $_" "ERROR"
        }

        # 检查最大迭代次数
        if ($MaxIterations -gt 0 -and $iteration -ge $MaxIterations) {
            Write-Log "达到最大迭代次数 ($MaxIterations)，退出"
            $continue = $false
        }

        # 延迟
        if ($continue -and $DelaySeconds -gt 0) {
            Write-Log "等待 $DelaySeconds 秒后继续..."
            Start-Sleep -Seconds $DelaySeconds
        }
    }

    Write-Log "============================================"
    Write-Log "  AI自动开发系统 - 结束"
    Write-Log "  总迭代次数: $iteration"
    Write-Log "============================================"
}

# 启动
Start-MainLoop
