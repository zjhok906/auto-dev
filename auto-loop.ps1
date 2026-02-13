# ============================================
# AI自动开发系统 - 全自动循环执行器
# ============================================
# 无需人工干预的无限循环运行
# 基于 Anthropic 论文 + claude-mem 记忆系统
# ============================================

param(
    [string]$ProjectPath = "E:\opcode-enhanced\auto-dev",
    [int]$DelaySeconds = 10,
    [switch]$AutoCommit = $true,
    [switch]$AutoTest = $true
)

$ErrorActionPreference = "Continue"
$iteration = 0

# 颜色输出
function Write-ColorOutput {
    param([string]$Message, [string]$Color = "White")
    Write-Host $Message -ForegroundColor $Color
}

# 记录到日志
function Write-Progress {
    param([string]$Message)
    $timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    $logEntry = "### [$timestamp] $Message"
    Add-Content -Path "$ProjectPath\progress.txt" -Value $logEntry
    Write-ColorOutput "[$timestamp] $Message" "Cyan"
}

# 更新任务状态
function Update-TaskStatus {
    param([int]$TaskId, [string]$Status, [string]$Notes = "")

    $tasksFile = "$ProjectPath\tasks.json"
    $tasks = Get-Content $tasksFile | ConvertFrom-Json

    foreach ($task in $tasks.tasks) {
        if ($task.id -eq $TaskId) {
            $task.status = $Status
            $task.notes = $Notes
            if ($Status -eq "completed") {
                $task.completedAt = Get-Date -Format "yyyy-MM-ddTHH:mm:ssZ"
                $tasks.status.totalCompleted++
            }
            break
        }
    }

    $tasks.status.lastUpdated = Get-Date -Format "yyyy-MM-ddTHH:mm:ssZ"
    $tasks | ConvertTo-Json -Depth 10 | Set-Content $tasksFile
}

# 自动 Git 提交
function Invoke-AutoCommit {
    param([string]$Message)

    Push-Location $ProjectPath

    $status = git status --porcelain
    if ($status) {
        git add .
        $commitMsg = "auto: $Message`n`nCo-Authored-By: GLM-5 Auto-Dev System <auto-dev@system>"
        git commit -m $commitMsg
        $hash = git rev-parse --short HEAD
        Write-Progress "自动提交: $hash - $Message"
    }

    Pop-Location
}

# 获取下一个待处理任务
function Get-NextTask {
    $tasksFile = "$ProjectPath\tasks.json"
    if (Test-Path $tasksFile) {
        $tasks = Get-Content $tasksFile | ConvertFrom-Json
        return $tasks.tasks | Where-Object { $_.status -eq "pending" } | Select-Object -First 1
    }
    return $null
}

# 检查是否所有任务完成
function Test-AllTasksCompleted {
    $tasksFile = "$ProjectPath\tasks.json"
    if (Test-Path $tasksFile) {
        $tasks = Get-Content $tasksFile | ConvertFrom-Json
        $pending = $tasks.tasks | Where-Object { $_.status -eq "pending" }
        return ($pending.Count -eq 0)
    }
    return $true
}

# 执行单次迭代
function Invoke-SingleIteration {
    param([int]$IterNum)

    Write-ColorOutput "`n============================================" "Yellow"
    Write-ColorOutput "  迭代 #$IterNum 开始" "Yellow"
    Write-ColorOutput "  时间: $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')" "Yellow"
    Write-ColorOutput "============================================`n" "Yellow"

    # 1. 读取上下文
    Write-ColorOutput "[1/6] 读取上下文..." "Green"

    $progressFile = "$ProjectPath\progress.txt"
    if (Test-Path $progressFile) {
        $recentProgress = Get-Content $progressFile -Tail 10
        Write-ColorOutput "最近进度:" "Gray"
        $recentProgress | ForEach-Object { Write-ColorOutput "  $_" "DarkGray" }
    }

    # 2. 获取下一个任务
    Write-ColorOutput "`n[2/6] 获取下一个任务..." "Green"

    $currentTask = Get-NextTask

    if (-not $currentTask) {
        Write-ColorOutput "没有待处理的任务！" "Yellow"

        if (Test-AllTasksCompleted) {
            Write-ColorOutput "所有任务已完成！项目结束。" "Green"
            return $false
        }

        return $true
    }

    Write-ColorOutput "任务: [$($currentTask.id)] $($currentTask.description)" "White"
    Write-ColorOutput "优先级: $($currentTask.priority)" "White"
    Write-ColorOutput "类别: $($currentTask.category)" "White"

    # 3. 标记任务为进行中
    Write-ColorOutput "`n[3/6] 标记任务为进行中..." "Green"
    Update-TaskStatus -TaskId $currentTask.id -Status "in_progress" -Notes "开始于迭代 #$IterNum"
    Write-Progress "开始任务 #$($currentTask.id): $($currentTask.description)"

    # 4. 构建执行指令
    Write-ColorOutput "`n[4/6] 构建执行指令..." "Green"

    $executionPrompt = @"

========================================
自动开发任务 - 迭代 #$IterNum
========================================

## 当前任务信息
- ID: $($currentTask.id)
- 描述: $($currentTask.description)
- 优先级: $($currentTask.priority)
- 类别: $($currentTask.category)

## 执行步骤
$($currentTask.steps -join "`n")

## 必须遵守的规则
1. 只处理这一个任务，不要尝试做多件事
2. 每完成一步就更新 progress.txt
3. 测试通过后才能标记任务完成
4. 代码必须处于可运行状态

## 立即执行
请立即开始执行上述任务。完成后：
1. 更新 tasks.json 中此任务的状态为 completed
2. 更新 progress.txt 记录完成情况
3. 提交 Git commit

"@

    # 5. 执行任务 (这里输出指令让用户在另一个窗口执行)
    Write-ColorOutput "`n[5/6] 任务指令已生成" "Green"
    Write-ColorOutput "========================================" "Magenta"
    Write-ColorOutput "请在新的终端窗口执行以下命令:" "Magenta"
    Write-ColorOutput "" "Magenta"
    Write-ColorOutput "  cd $ProjectPath" "Cyan"
    Write-ColorOutput "  claude" "Cyan"
    Write-ColorOutput "" "Magenta"
    Write-ColorOutput "然后粘贴以下内容作为提示词:" "Magenta"
    Write-ColorOutput "========================================" "Magenta"
    Write-Host $executionPrompt
    Write-ColorOutput "========================================`n" "Magenta"

    # 6. 等待任务完成
    Write-ColorOutput "[6/6] 等待任务完成..." "Green"
    Write-ColorOutput "任务完成后按 Enter 继续下一次迭代..." "White"

    Read-Host

    # 自动提交
    if ($AutoCommit) {
        Invoke-AutoCommit -Message "迭代 #$IterNum - 任务 #$($currentTask.id)"
    }

    Write-Progress "完成迭代 #$IterNum"
    return $true
}

# 主函数
function Start-AutoLoop {
    Write-ColorOutput @"

  ╔════════════════════════════════════════════════╗
  ║     AI 自动开发系统 - 全自动循环执行器          ║
  ║                                                ║
  ║  基于 Anthropic 论文                            ║
  ║  《Effective Harnesses for Long-Running Agents》║
  ║                                                ║
  ║  适配: GLM-5 + Windows                         ║
  ║  记忆: claude-mem                               ║
  ╚════════════════════════════════════════════════╝

"@ "Cyan"

    Write-ColorOutput "项目路径: $ProjectPath" "White"
    Write-ColorOutput "迭代间隔: $DelaySeconds 秒" "White"
    Write-ColorOutput "自动提交: $AutoCommit" "White"
    Write-ColorOutput ""

    # 无限循环
    while ($true) {
        $iteration++

        try {
            $continue = Invoke-SingleIteration -IterNum $iteration

            if (-not $continue) {
                Write-ColorOutput "`n所有任务已完成！退出循环。" "Green"
                break
            }
        } catch {
            Write-ColorOutput "错误: $_" "Red"
            Write-Progress "错误: $_"
        }

        # 延迟
        if ($DelaySeconds -gt 0) {
            Write-ColorOutput "`n等待 $DelaySeconds 秒后继续..." "DarkGray"
            Start-Sleep -Seconds $DelaySeconds
        }
    }

    Write-ColorOutput "`n============================================" "Yellow"
    Write-ColorOutput "  AI自动开发系统 - 结束" "Yellow"
    Write-ColorOutput "  总迭代次数: $iteration" "Yellow"
    Write-ColorOutput "============================================" "Yellow"
}

# 启动
Start-AutoLoop
