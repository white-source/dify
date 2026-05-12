# Dify 实践任务：Debug Chat 面板新增 Trace ID 透传与展示

> **难度**：中级（Level 6~7）  
> **类型**：功能扩展（跨 Web + API）  
> **时长**：2~4 小时  
> **学习收获**：前后端联动、SSE 链路追踪、日志排查能力

---

## 📋 任务目标

### 三个核心要求

1. **前端输入** - Debug 面板可输入或自动生成 `external_trace_id`
2. **后端追踪** - API 接住 trace_id 并参与整个执行链路
3. **前端显示** - 页面展示请求的 `task_id`，便于查询日志

### 为什么这个任务值得做

✅ **跨层学习** - 涉及 Web（页面+service）、API（controller+service）、执行引擎

✅ **实战价值** - 直接支撑生产环境的调试和故障排查

✅ **路径对齐** - 与 Tour 里的 SSE、异步任务、前后端联动完全关联

✅ **实现优雅** - 最小改动，充分利用现有基础设施

---

## 🔍 现状分析

目前代码已有的基础：

| 组件 | 现状 | 需要改进 |
|-----|------|--------|
| Chat 调试路径 | ✅ 已有 `get_external_trace_id(request)` | - |
| Completion 调试路径 | ❌ 缺少该逻辑 | 对齐 Chat 路径 |
| 前端 Debug 组件 | ✅ 有完整请求+SSE | 添加 trace_id 参数 |
| 生成服务 | ✅ 统一汇聚点 | 确保参数透传 |

---

## 🛠️ 改动方案（4 个层级）

### 第 1 层：Web 页面（前端 UI）

**文件**：`web/app/components/app/configuration/debug/debug-with-single-model/index.tsx`

**改动清单**：
- 添加状态变量：externalTraceId、taskId
- 添加输入框：用户可手动输入或生成
- 发送逻辑：把 trace id 传给 service
- UI 展示：显示当前请求的 trace_id 和 task_id

**代码改动量**：~30 行

**关键代码**：

```typescript
// 状态定义
const [externalTraceId, setExternalTraceId] = useState('');
const [taskId, setTaskId] = useState('');

// 生成默认 trace id
const getTraceId = () => {
  if (externalTraceId) return externalTraceId;
  return `debug-${Date.now()}`;
};

// 发送时传递
const doSend = (message) => {
  const traceId = getTraceId();
  handleSend(message, [], false, null, traceId);
};
```

---

### 第 2 层：Web Service（前端服务层）

**文件**：`web/service/debug.ts`

**改动清单**：
- 函数签名增加 externalTraceId 参数
- 请求头添加 X-External-Trace-ID
- SSE 事件处理：提取并返回 task_id
- 保持向后兼容

**代码改动量**：~20 行

**关键代码**：

```typescript
// 函数签名
export async function sendCompletionMessage(
  params: CompletionParams,
  externalTraceId?: string,
) {
  // 构造请求头
  const headers = {
    'X-External-Trace-ID': externalTraceId || '',
    ...existingHeaders,
  };

  // SSE 处理
  const onMessage = (event) => {
    if (event.task_id) {
      onTaskIdReceived?.(event.task_id);
    }
  };
}
```

---

### 第 3 层：API Controller（后端接口）

**文件**：`api/controllers/console/app/completion.py`

**改动清单**：
- 读取请求头 X-External-Trace-ID
- 调用 get_external_trace_id(request) 获取值
- 传给生成服务
- SSE 首帧附带 task_id

**代码改动量**：~15 行

**关键代码**：

```python
# 入口处理
@your_route_decorator
def chat_messages_post():
    # 读取 trace id
    external_trace_id = get_external_trace_id(request)
    logger.info(f"Chat request received trace_id={external_trace_id}")
    
    # 传给生成服务
    generate_result = AppGenerateService.generate(
        ...,
        external_trace_id=external_trace_id,
        ...
    )
    
    # 首帧事件带 task_id
    first_event = {
        'event': 'message_start',
        'task_id': task_id,
        'trace_id': external_trace_id,
    }
```

---

### 第 4 层：生成服务（后端汇聚点）

**文件**：`api/services/app_generate_service.py`

**改动清单**：
- 确认 generate() 接收 external_trace_id 参数
- 在日志中记录 trace_id
- 分支分发时传递 trace_id 给子执行器
- 不需要大幅改写，主要确保透传

**代码改动量**：~10 行

**关键代码**：

```python
def generate(
    self,
    ...,
    external_trace_id: str | None = None,
    ...,
) -> GeneratorResult:
    
    # 日志记录
    logger.info(
        f"generate app_id={app_model.id} "
        f"mode={effective_mode} "
        f"trace_id={external_trace_id}"
    )
    
    # 分发到具体执行器
    match effective_mode:
        case AppMode.CHAT:
            return self._generate_chat(
                ...,
                external_trace_id=external_trace_id,
            )
```

---

## ✅ 验收标准

### 功能清单

| 功能 | 验收标准 | 检查方法 |
|-----|--------|--------|
| 用户输入 trace id | 页面显示输入值 | 看页面 UI |
| 自动生成 trace id | 不填时自动生成 `debug-${time}` | 不填发送 |
| API 接收 | 日志能看到 trace id | grep 日志 |
| 前端显示 task id | 页面显示返回的 task_id | 看页面 UI |
| SSE 流式保持 | 长请求中 trace_id 始终显示 | 发长输出请求 |
| 兼容性 | 不填 trace id 时不报错 | 不填发送 |

### 检查清单

完成后逐项检查：

- [ ] 页面上能看到 Trace ID 输入框
- [ ] 手动输入后能成功发送请求
- [ ] API 日志能搜到该 trace id
- [ ] 页面显示请求返回的 task_id
- [ ] 不输入时自动生成并工作正常
- [ ] Completion 调试接口也支持 trace id
- [ ] 没有破坏现有调试流程

---

## 🔬 结果验证

### 验证 1：基础流程

```bash
# 步骤
1. 打开 Debug Chat 面板
2. 输入 Trace ID：debug-001
3. 输入问题并发送
4. 观察页面显示 trace_id 和 task_id

# 预期结果 ✓
- 页面显示 "Trace ID: debug-001"
- 页面显示 "Task ID: task-xxxx"
- Chat 返回结果正常
```

### 验证 2：API 日志追踪

```bash
# 步骤
1. 查看 API 日志（tail -f api.log）
2. 发送一个带 trace id 的请求
3. 搜索：grep "debug-001" api.log

# 预期结果 ✓
找到至少 2 条日志：
  - Controller 入口：receive trace_id=debug-001
  - 生成服务：generate trace_id=debug-001
```

### 验证 3：SSE 流式保持

```bash
# 步骤
1. 输入会产生长输出的问题
2. 请求发送后观察 UI
3. 检查 DevTools -> Network -> Response

# 预期结果 ✓
- 页面 trace_id 始终显示
- SSE 首帧包含 task_id 字段
```

### 验证 4：兼容性

```bash
# 步骤
1. Trace ID 输入框不填任何内容
2. 发送请求

# 预期结果 ✓
- 自动生成 debug-${timestamp}
- 请求正常工作，无报错
```

---

## 📚 学习收获

### 能力进阶

完成后从"读代码"升级到"改代码"：

| 阶段 | 能力 | 检验方法 |
|-----|------|--------|
| 前 | 能读懂代码流向 | 看源码能理解逻辑 |
| 后 | 能改功能 | 改完代码能测试通过 |
| 后 | 能调试问题 | 用 trace_id 快速定位问题 |

### Tour 级别对应

| Tour Level | 这个任务涉及的内容 | 学到的东西 |
|----------|------------------|----------|
| Level 2 | Controller 参数处理 | 如何读请求头并转发 |
| Level 3 | 生成服务汇聚 | 参数如何透传到下游 |
| Level 6 | 异步任务追踪 | 日志中的 trace_id 作用 |
| Level 7 | 前后端联动 | 完整的链路追踪 |

### 生产价值

这不是"花哨按钮"，而是生产级工具：

🔍 **快速定位** - 用一个 ID 串联所有相关日志

🛠️ **用户支持** - 用户提供 trace_id，工程师快速复现

📊 **性能分析** - 追踪每一步的执行时间

🚨 **故障排查** - 生产环境问题快速诊断

---

## 📂 快速索引

需要改的 4 个文件：

| 文件 | 层级 | 改动量 |
|-----|-----|--------|
| [index.tsx](../../web/app/components/app/configuration/debug/debug-with-single-model/index.tsx) | 页面 | ~30 行 |
| [debug.ts](../../web/service/debug.ts) | Service | ~20 行 |
| [completion.py](../../api/controllers/console/app/completion.py) | Controller | ~15 行 |
| [app_generate_service.py](../../api/services/app_generate_service.py) | 生成服务 | ~10 行 |

**总计**：~75 行代码改动

---

## 🚀 开始指南

### 做之前

✓ 通读一遍这个文档

✓ 确认理解 4 层改动分别在哪里

✓ 准备好测试环境（日志查看、浏览器开发者工具）

### 做的时候

✓ 按 1 → 2 → 3 → 4 的顺序

✓ 每改完一步立即测试，确保不破坏

✓ 遇到问题时查看 Tour 的相关 Level

### 做完后

✓ 逐项验证 4 个验证方案

✓ 写一份 2~3 分钟的复盘总结

✓ 考虑提交一个 PR（即使对着自己的仓库）

---

**加油！完成这个任务后，你就真正掌握了 Dify 的核心了。🚀**
