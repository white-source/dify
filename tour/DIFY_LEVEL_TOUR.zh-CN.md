# Dify 源码分级学习 Tour（Level Guide）

这份 Tour 目标是：按“先跑通、再看懂、再改造”的路径，逐步掌握 Dify。

学习建议：
- 每个 Level 先完成“最小阅读”，再做“动手任务”。
- 不追求一次读完，追求每一级都能回答“这个层是怎么工作的”。
- 估算总时长：20~35 小时（含实践）。

---

## 初级 / 中级 / 高级能力分层

这部分不是按“看了多少文件”来划分，而是按“你能不能独立解释、排查、改动 Dify”来划分。

### 初级

- 预计时间：`1 ~ 3 天`，约 `6 ~ 12 小时`
- 对应范围：`Level 0 ~ Level 2`
- 你应该掌握：
  - 能本地跑起 `web`、`api`、`worker`、中间件。
  - 能说清楚 `web -> api -> worker` 的基本关系。
  - 能从一个页面动作追到 controller。
  - 知道 `console / web / service_api` 三类接口的大致区别。
- 你应该能做：
  - 找到一个请求对应的 controller 文件。
  - 看懂基本装饰器和参数校验。
  - 判断某个问题更像是前端、接口层还是 worker 层。
- 验收标准：
  - 你能独立画出最简运行拓扑图。
  - 你能用 5 句话讲清一次请求从页面到 controller 的路径。
  - 你能解释为什么 worker 不能缺席。

### 中级

- 预计时间：`4 ~ 8 天`，约 `20 ~ 35 小时`
- 对应范围：`Level 3 ~ Level 6`
- 你应该掌握：
  - 知道 `AppGenerateService.generate()` 为什么是核心汇聚点。
  - 能区分 Chat 主链路和 Workflow 主链路。
  - 能解释 blocking、streaming、async worker 三种执行形态。
  - 能理解 `WorkflowEntry -> GraphEngine -> NodeRuntime` 的职责分层。
  - 能看懂 SSE 与后台任务的协作关系。
- 你应该能做：
  - 独立追一条 Chat 请求到模型调用结束。
  - 独立追一条 Workflow 请求到节点事件回流结束。
  - 定位一次“为什么没返回结果”或“为什么节点失败”的问题。
- 验收标准：
  - 你能画出 Chat 和 Workflow 的对照调用链。
  - 你能解释 RAG、memory、prompt 组装分别在哪一层发生。
  - 你能解释事件为什么有时从 API 直接返回，有时要从 Worker 回流。

### 高级

- 预计时间：`2 ~ 6 周`，约 `60 ~ 120 小时`
- 对应范围：`Level 7 ~ Level 8` 加上真实改造实践
- 你应该掌握：
  - 前端调试面板、后端 controller、生成服务、worker、workflow runtime 的完整联动。
  - 主要扩展点的位置：workflow node、tool provider、controller、前端调试入口。
  - 常见故障的排查路径：API、Celery、Worker、Redis、DB、SSE。
  - Dify 中“配置、运行时、状态、事件”四类对象的边界。
- 你应该能做：
  - 新增一个最小可用 workflow node。
  - 新增一个 console 接口并从前端触发。
  - 独立定位一次复杂执行失败并给出修复方案。
  - 对现有执行链做局部改造而不破坏整体链路。
- 验收标准：
  - 你能完成一次跨 `web + api + worker` 的小功能改动。
  - 你能把一次线上问题拆成“入口、分发、执行、事件、回流”五段排查。
  - 你能在不看文档的情况下，口述核心调用链和关键文件位置。

### 如何判断自己处在哪一层

如果你现在：

- 只能跑起来，能点通页面，但还讲不清调用链：你在初级。
- 能顺着源码追到 Chat / Workflow 主链，并能排查大部分执行问题：你在中级。
- 能独立扩展节点、改接口、接前端，并处理复杂链路问题：你在高级。

### 最现实的学习预期

- 有 Python / Flask / Celery 基础：通常 `1 周左右` 可以到中级。
- 有 LangChain / workflow engine 经验：通常 `2 ~ 3 周` 可以摸到高级边缘。
- 如果这类 AI 应用框架是第一次系统接触：更现实的周期是 `2 ~ 4 周` 到中级，`1 ~ 2 个月` 到比较稳的高级。

---

## Dify 架构核心调用链路图

下面这张图可以当成你阅读源码时的总导航：先看启动装配，再看前端请求如何进入 API，最后分成 Chat 主链路和 Workflow 主链路，并理解 SSE 与 Celery/Worker 的协作。

```text
+----------------------------+
| Browser / Console / Web UI |
+----------------------------+
              |
              v
+-----------------------------------------------+
| web/service/base.ts / debug.ts / workflow.ts  |
+-----------------------------------------------+
              |
              v
+---------------------------------------------------+
| Flask Blueprints                                 |
| /console/api   /api   /v1                        |
+---------------------------------------------------+
              |
              v
+---------------------------------------------------+
| Controller Decorators                            |
| setup_required / login_required / get_app_model  |
+---------------------------------------------------+
              |
              v
+-----------------------------------+
| AppGenerateService.generate()     |
+-----------------------------------+
              |
      +-------+--------+
      |                |
      v                v
+----------------+   +--------------------+
| ChatGenerator  |   | WorkflowGenerator  |
+----------------+   +--------------------+
      |                |
      v                v
+----------------+   +-------------------------------+
| ChatAppRunner  |   | WorkflowEntry / GraphEngine   |
+----------------+   +-------------------------------+
      |                |
      v                v
+-------------------------------+   +---------------------------+
| Prompt + Memory + RAG + LLM   |   | Node Runtime + Events     |
+-------------------------------+   +---------------------------+
      |                |
      +--------+-------+
               |
               v
       +----------------------+
       | blocking or streaming|
       +----------------------+
          |                |
          v                v
  +---------------+   +------------------+
  | HTTP Response |   | SSE Event Stream |
  +---------------+   +------------------+

Startup path:
app.py -> app_factory.create_app() -> initialize_extensions()
       -> db / redis / celery / otel / blueprints -> controllers

Async workflow path:
AppGenerateService.generate()
    -> Celery task queue
    -> Worker
    -> WorkflowEntry / GraphEngine
    -> Redis / DB / Trace
    -> SSE event stream
```

### 读图方法

1. 启动阶段先看 `app.py -> app_factory.py -> extensions/ext_blueprints.py`，理解应用是怎么被装起来的。
2. 请求阶段看 `web/service/* -> controllers/* -> AppGenerateService.generate()`，这是统一入口。
3. 业务阶段分两支：Chat 重点是 prompt/memory/RAG/model call；Workflow 重点是 graph/node/variable pool/event。
4. 执行形态再分两支：blocking 直接返回 HTTP；streaming 通过 SSE 持续吐事件。
5. 只要涉及长耗时 workflow，就继续追 `Celery -> Worker -> WorkflowEntry -> GraphEngine`。

### 对应源码文件

- 启动装配： [app.py](../api/app.py)、[app_factory.py](../api/app_factory.py)、[ext_blueprints.py](../api/extensions/ext_blueprints.py)、[celery_entrypoint.py](../api/celery_entrypoint.py)
- 前端服务入口： [base.ts](../web/service/base.ts)、[debug.ts](../web/service/debug.ts)、[workflow.ts](../web/service/workflow.ts)
- 控制器入口： [completion.py](../api/controllers/console/app/completion.py)、[completion.py](../api/controllers/web/completion.py)、[workflow.py](../api/controllers/console/app/workflow.py)、[workflow_run.py](../api/controllers/console/app/workflow_run.py)、[workflow.py](../api/controllers/web/workflow.py)
- 统一生成入口： [app_generate_service.py](../api/services/app_generate_service.py)、[app_invoke_entities.py](../api/core/app/entities/app_invoke_entities.py)
- Chat 主链路： [app_generator.py](../api/core/app/apps/chat/app_generator.py)、[app_runner.py](../api/core/app/apps/chat/app_runner.py)、[token_buffer_memory.py](../api/core/memory/token_buffer_memory.py)、[dataset_retrieval.py](../api/core/rag/retrieval/dataset_retrieval.py)、[model_manager.py](../api/core/model_manager.py)
- Workflow 主链路： [app_generator.py](../api/core/app/apps/workflow/app_generator.py)、[app_runner.py](../api/core/app/apps/workflow/app_runner.py)、[workflow_entry.py](../api/core/workflow/workflow_entry.py)、[node_factory.py](../api/core/workflow/node_factory.py)、[node_runtime.py](../api/core/workflow/node_runtime.py)、[variable_pool_initializer.py](../api/core/workflow/variable_pool_initializer.py)
- 异步与任务： [workflow_execute_task.py](../api/tasks/app_generate/workflow_execute_task.py)、[workflow_execution_tasks.py](../api/tasks/workflow_execution_tasks.py)、[async_workflow_tasks.py](../api/tasks/async_workflow_tasks.py)

### 建议阅读顺序

1. 启动入口：先读 `app.py` 和 `app_factory.py`，看应用是怎么建起来的。
2. 请求入口：再读 `web/service/base.ts` 和 `debug.ts`，确认前端请求怎么发。
3. 控制器闸门：再读 `controllers/.../completion.py` 与 `controllers/.../workflow.py`，看权限和参数注入。
4. 统一分发：再读 `app_generate_service.py`，确认请求如何被分到 Chat 或 Workflow。
5. 业务主链：最后按你的目标进入 `chat/app_runner.py` 或 `workflow_entry.py` 深挖。

### 源码阅读问答卡片

1. `app_factory.create_app()` 在把请求真正交给 controller 之前，完成了哪几类初始化。
2. 前端从 `web/service/*` 发出的请求，是如何被映射到 `/console/api`、`/api`、`/v1` 这三组蓝图前缀上的。
3. `AppGenerateService.generate()` 为什么能成为 Chat 和 Workflow 的统一汇聚点，而不是直接在 controller 内部分叉。
4. 哪些场景会直接返回 blocking HTTP，哪些场景会进入 streaming 或异步 worker 路径。
5. 如果一次 workflow 请求页面无输出，你会按这张总图从哪 5 个节点开始排查。

## Chat 专项调用链路图

这张图只保留 Chat/Completion 主链路，适合你在读 `chat/app_runner.py` 时对照看。

```text
+------------------------------+
| Frontend Debug / Chat Page   |
+------------------------------+
             |
             v
+-----------------------------------------------+
| web/service/debug.ts -> ssePost() / request() |
+-----------------------------------------------+
             |
             v
+---------------------------------------------------+
| controllers/console/app/completion.py            |
| controllers/web/completion.py and related APIs   |
+---------------------------------------------------+
             |
             v
+-----------------------------------+
| AppGenerateService.generate()     |
+-----------------------------------+
             |
             v
+-----------------------------+
| ChatAppGenerator.generate() |
+-----------------------------+
             |
             v
+--------------------------+
| ChatAppRunner.run()      |
+--------------------------+
             |
             v
+---------------------------------------------+
| Organize prompt message list                |
| system prompt + user query + history        |
+---------------------------------------------+
             |
       +------+------+
       |             |
       v             v
+---------------+   +----------------------+
| Memory loader |   | Dataset retrieval    |
| token buffer  |   | RAG recall / rerank  |
+---------------+   +----------------------+
       |             |
       +------+------+
             |
             v
+--------------------------------------+
| ModelManager -> ModelInstance.invoke |
+--------------------------------------+
             |
       +------+------+
       |             |
       v             v
+---------------+   +--------------------+
| blocking resp |   | streaming chunks    |
+---------------+   +--------------------+
                          |
                          v
                  +--------------------+
                  | SSE to frontend    |
                  +--------------------+
```

Chat 阅读抓手：
- 入口先看 `completion.py` 或对应 chat controller，确认 payload 是怎么组出来的。
- 中段重点看 `ChatAppRunner` 怎样拼 prompt、挂 memory、接入 RAG。
- 末段重点看 `ModelManager` 之后的模型调用，以及流式输出如何转换成 SSE。

### 图 -> 文件 -> 阅读顺序

对应源码文件：
- 前端页面入口： [index.tsx](../web/app/components/app/configuration/debug/debug-with-single-model/index.tsx)
- 前端请求封装： [debug.ts](../web/service/debug.ts)、[base.ts](../web/service/base.ts)
- 后端控制器： [completion.py](../api/controllers/console/app/completion.py)、[completion.py](../api/controllers/web/completion.py)、[completion.py](../api/controllers/service_api/app/completion.py)
- 统一生成入口： [app_generate_service.py](../api/services/app_generate_service.py)
- Chat 分发与执行： [app_generator.py](../api/core/app/apps/chat/app_generator.py)、[app_runner.py](../api/core/app/apps/chat/app_runner.py)
- 记忆与检索： [token_buffer_memory.py](../api/core/memory/token_buffer_memory.py)、[dataset_retrieval.py](../api/core/rag/retrieval/dataset_retrieval.py)
- 模型调用： [model_manager.py](../api/core/model_manager.py)

建议阅读顺序：
1. 先读前端 `debug-with-single-model/index.tsx`，确认页面动作如何触发请求。
2. 再读 `web/service/debug.ts`，确认是普通请求还是 SSE。
3. 再读 `controllers/console/app/completion.py`，看 payload 校验和装饰器。
4. 再读 `app_generate_service.py`，看它如何转到 Chat 分支。
5. 最后按 `chat/app_generator.py -> chat/app_runner.py -> token_buffer_memory.py -> dataset_retrieval.py -> model_manager.py` 深入。

### 源码阅读问答卡片

1. Console Chat 请求进入后端时，`completion.py` 把哪些字段转换成了内部调用实体。
2. `ChatAppRunner` 在组织最终 prompt 前，分别从 history、memory、dataset retrieval 拿到了什么。
3. RAG 开关关闭和开启时，哪一段调用链会明显变化，变化点落在哪几个文件里。
4. `ModelManager -> ModelInstance.invoke` 前后，输入和输出分别是什么形态。
5. 如果前端只能看到 SSE 已连接但没有 token 流回，你会优先检查 Chat 链上的哪 5 个位置。

## Workflow 专项调用链路图

这张图只保留 Workflow 主链路，适合你在读 `workflow_entry.py` 和 `node_runtime.py` 时使用。

```text
+--------------------------------+
| Frontend Workflow Debug / Run  |
+--------------------------------+
                               |
                               v
+--------------------------------------------+
| web/service/workflow.ts / debug.ts         |
+--------------------------------------------+
                               |
                               v
+------------------------------------------------+
| workflow related controllers                  |
| single node run / workflow run / stop run     |
+------------------------------------------------+
                               |
                               v
+-----------------------------------+
| AppGenerateService.generate()     |
+-----------------------------------+
                               |
                               v
+--------------------------------+
| WorkflowAppGenerator.generate() |
+--------------------------------+
                               |
                               v
+-------------------------------+
| WorkflowAppRunner.run()       |
+-------------------------------+
                               |
                               v
+-------------------------------+
| WorkflowEntry.run()           |
+-------------------------------+
                               |
      +---------+----------+
      |                    |
      v                    v
+-------------------+   +-------------------+
| parse root node   |   | init variable pool|
+-------------------+   +-------------------+
      |                    |
      +---------+----------+
            |
            v
+-------------------------------+
| DifyNodeFactory.build()       |
+-------------------------------+
            |
            v
+------------------------------------------------+
| GraphEngine.run()                               |
| execution limits / quota / observability layer |
+------------------------------------------------+
            |
            v
+-----------------------------------------------+
| NodeRuntime execute node one by one           |
| node_started / node_finished / loop events    |
+-----------------------------------------------+
            |
            v
+-----------------------------------------------+
| persist workflow state / publish events       |
+-----------------------------------------------+
            |
      +-------+--------+
      |                |
      v                v
+----------------+   +----------------------+
| sync response  |   | async worker + SSE   |
+----------------+   +----------------------+
```

Workflow 阅读抓手：
- 先确认请求有没有被转成异步任务，这是理解日志分散在 API 和 Worker 两边的前提。
- `WorkflowEntry` 负责把图配置变成可运行对象，`GraphEngine` 负责真正驱动图执行。
- `variable pool`、`node factory`、`node runtime` 是最值得反复看的三个点。

### 图 -> 文件 -> 阅读顺序

对应源码文件：
- 前端页面入口： [use-workflow-run.ts](../web/app/components/workflow-app/hooks/use-workflow-run.ts)、[use-workflow-run.ts](../web/app/components/workflow/hooks/use-workflow-run.ts)
- 前端请求封装： [workflow.ts](../web/service/workflow.ts)、[debug.ts](../web/service/debug.ts)
- 后端控制器： [workflow.py](../api/controllers/console/app/workflow.py)、[workflow_run.py](../api/controllers/console/app/workflow_run.py)、[workflow.py](../api/controllers/web/workflow.py)、[workflow_events.py](../api/controllers/web/workflow_events.py)
- 统一生成入口： [app_generate_service.py](../api/services/app_generate_service.py)
- Workflow 分发与执行： [app_generator.py](../api/core/app/apps/workflow/app_generator.py)、[app_runner.py](../api/core/app/apps/workflow/app_runner.py)
- Workflow 运行时： [workflow_entry.py](../api/core/workflow/workflow_entry.py)、[node_factory.py](../api/core/workflow/node_factory.py)、[node_runtime.py](../api/core/workflow/node_runtime.py)、[variable_pool_initializer.py](../api/core/workflow/variable_pool_initializer.py)
- 异步任务： [workflow_execute_task.py](../api/tasks/app_generate/workflow_execute_task.py)、[workflow_execution_tasks.py](../api/tasks/workflow_execution_tasks.py)

建议阅读顺序：
1. 先读 `use-workflow-run.ts`，看前端 run、stop、事件消费是怎么串起来的。
2. 再读 `web/service/workflow.ts`，确认调用的是哪个后端接口。
3. 再读 `controllers/console/app/workflow.py` 和 `workflow_run.py`，区分图配置管理、执行、停止三类职责。
4. 再读 `app_generate_service.py` 与 `workflow/app_generator.py`，看统一入口如何转进 workflow。
5. 最后按 `workflow_entry.py -> variable_pool_initializer.py -> node_factory.py -> node_runtime.py` 深入执行内核。

### 源码阅读问答卡片

1. Workflow 请求从 controller 进入后，在哪一层决定是同步执行还是异步投递给 worker。
2. `WorkflowEntry.run()` 在真正启动 GraphEngine 之前，做了哪几步必要初始化。
3. `variable pool`、`node factory`、`node runtime` 三者各自解决了什么问题。
4. GraphEngine 的 layer 机制把哪些横切能力叠加进执行过程。
5. 如果某个节点卡住不结束，你会顺着这张图去哪些文件里找 node start、node finish、state persist 的证据。

## 前端页面动作 -> 后端接口 -> Worker 事件回流时序图

这张图强调联动关系，不是类图，而是一次真实请求从页面发起到事件回流 UI 的过程。

```text
User/Page            Frontend Service         API Controller          GenerateService         Celery/Worker        Redis/DB/SSE        UI State
    |                       |                      |                        |                      |                    |                 |
    | click Run / Send      |                      |                        |                      |                    |                 |
    |---------------------->|                      |                        |                      |                    |                 |
    |                       | build payload        |                        |                      |                    |                 |
    |                       |--------------------->| parse + auth + app     |                      |                    |                 |
    |                       |                      | model inject           |                      |                    |                 |
    |                       |                      |----------------------->| choose app mode      |                    |                 |
    |                       |                      |                        | decide blocking or   |                    |                 |
    |                       |                      |                        | streaming / async    |                    |                 |
    |                       |                      |                        |----------+-----------|                    |                 |
    |                       |                      |                        |          |                                |                 |
    |                       |                      |                        |          +-----------> enqueue task      |                 |
    |                       |<------------------------------------------------ open SSE / return stream handle        |                 |
    |<====================== SSE connection alive ================================================================>|                 |
    |                       |                      |                        |                      | run workflow/chat  |                 |
    |                       |                      |                        |                      |------------------->| save state       |
    |                       |                      |                        |                      |                    | publish events   |
    |                       |<================================================================================================== SSE event
    | update node status / token stream / final result                                                                 |                 |
    |--------------------------------------------------------------------------------------------------------------->| update page     |
```

时序阅读抓手：
- 前端不是“等后端做完再拿结果”，而是很多场景下先建立 SSE 通道，再等后端持续推事件。
- API Controller 更像入口闸门，真正决定走 Chat 还是 Workflow、同步还是异步的是 `AppGenerateService.generate()`。
- 一旦进入 Worker，问题排查就要同时看 API 日志、Worker 日志、Redis/DB 中间状态。

### 图 -> 文件 -> 阅读顺序

对应源码文件：
- 前端请求侧： [base.ts](../web/service/base.ts)、[debug.ts](../web/service/debug.ts)、[workflow.ts](../web/service/workflow.ts)
- API 入口： [completion.py](../api/controllers/console/app/completion.py)、[workflow.py](../api/controllers/console/app/workflow.py)、[workflow_run.py](../api/controllers/console/app/workflow_run.py)
- 统一入口： [app_generate_service.py](../api/services/app_generate_service.py)
- Worker 任务： [celery_entrypoint.py](../api/celery_entrypoint.py)、[workflow_execute_task.py](../api/tasks/app_generate/workflow_execute_task.py)、[workflow_execution_tasks.py](../api/tasks/workflow_execution_tasks.py)
- 运行时与事件： [workflow_entry.py](../api/core/workflow/workflow_entry.py)、[node_runtime.py](../api/core/workflow/node_runtime.py)

建议阅读顺序：
1. 先看前端 service 怎么发请求和接收 SSE。
2. 再看 controller 怎么做鉴权、取 app、转给生成服务。
3. 再看 `app_generate_service.py` 如何决定 blocking、streaming、async。
4. 最后看 worker task 和 workflow runtime，理解事件是怎么回流前端的。

### 源码阅读问答卡片

1. 前端是在什么时机建立 SSE 连接的，是先等结果还是先等事件流。
2. API Controller 在这条链路里做了哪些闸门工作，哪些事情没有在 controller 内完成。
3. `AppGenerateService.generate()` 如何把一次页面动作分流成 blocking、streaming 或 enqueue task。
4. Worker 执行完成后，事件是通过什么介质回流到前端状态层的。
5. 如果页面显示“运行中”但没有任何节点更新，你会如何按时序图逐段定位断点。

## 按日志排查的 ASCII 链路图

这张图只保留故障定位最有价值的一条线：API、Worker、Redis、DB、SSE。你排查“为什么页面卡住、没事件、任务失败”时，优先按这张图走。

```text
+-------------+        +-------------+        +-------------+        +-------------+        +-------------+
| API Log     | -----> | Celery Queue| -----> | Worker Log  | -----> | Redis / DB  | -----> | SSE Output  |
+-------------+        +-------------+        +-------------+        +-------------+        +-------------+
      |                      |                      |                      |                      |
      |                      |                      |                      |                      |
      v                      v                      v                      v                      v
check request id      check task enqueue     check run_id / node_id   check state/event       check frontend
trace id / app id     delay / routing key    stack trace / event seq  workflow_run / queue    received events

Troubleshooting path:
1. API 有请求日志，但没有 enqueue 痕迹：先查 controller 和 AppGenerateService 分支判断。
2. 已 enqueue，但 Worker 没消费：查 Celery routing、worker 进程、queue backlog。
3. Worker 在跑，但 Redis/DB 没状态变化：查 workflow runtime、event publish、transaction。
4. Redis/DB 已有事件，但前端没更新：查 SSE 接口、event stream、前端消费逻辑。
5. 页面一直转圈：同时对齐 API request id、workflow run id、worker log 时间线。
```

### 图 -> 文件 -> 阅读顺序

对应源码文件：
- API 入口与日志起点： [completion.py](../api/controllers/console/app/completion.py)、[workflow.py](../api/controllers/console/app/workflow.py)、[workflow_run.py](../api/controllers/console/app/workflow_run.py)
- 应用装配与 Celery： [app_factory.py](../api/app_factory.py)、[celery_entrypoint.py](../api/celery_entrypoint.py)
- 任务分发： [workflow_execute_task.py](../api/tasks/app_generate/workflow_execute_task.py)、[workflow_execution_tasks.py](../api/tasks/workflow_execution_tasks.py)、[async_workflow_tasks.py](../api/tasks/async_workflow_tasks.py)
- Worker 执行内核： [workflow_entry.py](../api/core/workflow/workflow_entry.py)、[node_runtime.py](../api/core/workflow/node_runtime.py)
- 可观测与追踪： [ext_otel.py](../api/extensions/ext_otel.py)
- 前端 SSE 消费： [debug.ts](../web/service/debug.ts)、[use-workflow-run.ts](../web/app/components/workflow-app/hooks/use-workflow-run.ts)

建议阅读顺序：
1. 先从 controller 日志起点看 request id、app id、user id。
2. 再看 Celery 任务文件，确认任务是否真的入队、由谁消费。
3. 再看 `workflow_entry.py` 与 `node_runtime.py`，定位失败是在图初始化还是节点执行。
4. 最后看 `debug.ts` 和前端 hook，确认 SSE 事件有没有被正确消费。

### 源码阅读问答卡片

1. 一次异常请求里，哪几个 id 最值得先对齐，为什么是它们。
2. API 已经打出请求日志但 worker 没反应时，你会先怀疑生成服务分支判断还是 Celery 入队链路，依据是什么。
3. Worker 有日志但 Redis 或 DB 没状态变化时，最可能断在哪几层。
4. Redis 或 DB 已有事件但页面不更新时，前端最该检查哪两个文件。
5. 你如何用这张图把“页面卡住”拆成 API、队列、worker、状态存储、SSE 五段来逐段排除。

## Console Chat 请求细化时序图

这张图贴近控制台里点一次 Debug Chat 的真实路径。

```text
User               Debug Page             web/service/debug.ts      console/app/completion.py    AppGenerateService      ChatAppRunner         SSE / UI
 |                     |                           |                           |                        |                    |                 |
 | click Debug Run     |                           |                           |                        |                    |                 |
 |-------------------->| collect form values       |                           |                        |                    |                 |
 |                     |-------------------------->| ssePost() / request()     |                        |                    |                 |
 |                     |                           |-------------------------->| validate payload       |                    |                 |
 |                     |                           |                           | load app / auth        |                    |                 |
 |                     |                           |                           |----------------------->| choose CHAT mode    |                 |
 |                     |                           |                           |                        |------------------->| build prompt     |
 |                     |                           |                           |                        |                    | memory / RAG     |
 |                     |                           |                           |                        |                    | invoke model     |
 |                     |<================================================================================================================ stream chunks
 | UI append tokens    | update debug panel        | consume SSE               |                        |                    |                 |
 |<---------------------------------------------------------------------------------------------------------------------------------------|
```

### 图 -> 文件 -> 阅读顺序

对应源码文件：
- 页面入口： [index.tsx](../web/app/components/app/configuration/debug/debug-with-single-model/index.tsx)
- 前端请求： [debug.ts](../web/service/debug.ts)
- 控制器： [completion.py](../api/controllers/console/app/completion.py)
- 统一入口： [app_generate_service.py](../api/services/app_generate_service.py)
- Chat 执行： [app_runner.py](../api/core/app/apps/chat/app_runner.py)

建议阅读顺序：
1. 页面组件先看收集了哪些调试参数。
2. `debug.ts` 再看这些参数如何被发成 SSE 请求。
3. `completion.py` 再看这些字段如何被转成调用实体。
4. `app_generate_service.py` 和 `chat/app_runner.py` 最后看真正执行。

### 源码阅读问答卡片

1. Debug 页面把哪些用户输入和调试参数打包成了请求 payload。
2. `debug.ts` 为什么要走 `ssePost()`，它和普通 request 在消费结果上的差异是什么。
3. `console/app/completion.py` 在鉴权、取 app、构造调用参数三个动作里分别做了什么。
4. `ChatAppRunner` 是按什么顺序把 prompt、memory、RAG、model invocation 串起来的。
5. 如果控制台 Debug Chat 能发请求但始终没有 token 回显，你会先查页面、service、controller、generate service、runner 中的哪一个点。

## Workflow Debug 请求细化时序图

这张图贴近 Workflow 调试面板里点一次 Run 或 Single Node Run 的真实路径。

```text
User              Workflow Page / Hook     web/service/workflow.ts    console/app/workflow.py     AppGenerateService      Worker / GraphEngine      SSE / UI
 |                         |                         |                           |                        |                       |                 |
 | click Run / Single Node |                         |                           |                        |                       |                 |
 |------------------------>| use-workflow-run.ts     |                           |                        |                       |                 |
 |                         |------------------------>| runWorkflow / debug API   |                        |                       |                 |
 |                         |                         |-------------------------->| validate graph input   |                       |                 |
 |                         |                         |                           | load draft / app       |                       |                 |
 |                         |                         |                           |----------------------->| choose WORKFLOW mode  |                 |
 |                         |                         |                           |                        |---- enqueue task ---->| init graph       |
 |                         |<================================================================================================================= SSE event
 | update node state       | consume event stream    |                           |                        |                       | node started     |
 | update output / status  | refresh debug panel     |                           |                        |                       | node finished    |
 |<-----------------------------------------------------------------------------------------------------------------------------------------|
```

### 图 -> 文件 -> 阅读顺序

对应源码文件：
- 页面状态与 hook： [use-workflow-run.ts](../web/app/components/workflow-app/hooks/use-workflow-run.ts)、[use-workflow-run.ts](../web/app/components/workflow/hooks/use-workflow-run.ts)
- 前端请求： [workflow.ts](../web/service/workflow.ts)、[debug.ts](../web/service/debug.ts)
- 控制器： [workflow.py](../api/controllers/console/app/workflow.py)、[workflow_run.py](../api/controllers/console/app/workflow_run.py)
- 统一入口： [app_generate_service.py](../api/services/app_generate_service.py)
- 异步任务与执行： [workflow_execute_task.py](../api/tasks/app_generate/workflow_execute_task.py)、[workflow_entry.py](../api/core/workflow/workflow_entry.py)、[node_runtime.py](../api/core/workflow/node_runtime.py)

建议阅读顺序：
1. 先从 `use-workflow-run.ts` 看前端如何维护 run 状态。
2. 再看 `workflow.ts` 和 `debug.ts`，确认请求类型和事件消费。
3. 再看 `workflow.py` / `workflow_run.py`，区分调试执行、正式执行、停止执行。
4. 最后看 worker task 和 workflow runtime，理解节点事件如何生成并回流到页面。

### 源码阅读问答卡片

1. Workflow 调试面板里的 Run、Single Node Run、Stop 分别对应哪几类前端和后端入口文件。
2. `use-workflow-run.ts` 是如何维护当前 run 状态、节点状态和事件流消费的。
3. `console/app/workflow.py` 与 `workflow_run.py` 在职责上怎么分工，为什么不放在一个点里做完。
4. Worker 收到任务后，从 `workflow_execute_task.py` 到 `workflow_entry.py` 中间经过了哪几个关键阶段。
5. 如果页面能收到部分节点事件但最终状态不收敛，你会优先检查 hook、SSE、task、runtime 中的哪几个点。

---

## Level 0：启动与运行地图（建议 1~2 小时）

### 目标
- 在本地跑起 API / Web / Middleware。
- 建立对仓库分层的第一印象。

### 最小阅读
- [README.md](../README.md)
- [api/README.md](../api/README.md)
- [web/README.md](../web/README.md)
- [docker/README.md](../docker/README.md)
- [dev/start-api](../dev/start-api)
- [dev/start-web](../dev/start-web)
- [dev/start-worker](../dev/start-worker)
- [dev/start-docker-compose](../dev/start-docker-compose)

### 动手任务
1. 执行 setup + middleware + api + web + worker。
2. 打开控制台页面，确认可以进入安装/登录流程。
3. 画一张你自己的“运行拓扑图”：浏览器 -> web -> api -> db/redis/celery。

### 验收标准
- 你能解释 `web` 与 `api` 的端口和作用。
- 你知道 worker 为什么必须单独启动。

---

## Level 1：应用启动与扩展装配（建议 2~3 小时）

### 目标
- 看懂 Dify API 是如何被创建、初始化、装配扩展和蓝图的。

### 最小阅读
- [api/app.py](../api/app.py)
- [api/app_factory.py](../api/app_factory.py)
- [api/extensions/ext_blueprints.py](../api/extensions/ext_blueprints.py)
- [api/celery_entrypoint.py](../api/celery_entrypoint.py)

### 你要回答的问题
1. `create_app()` 返回的两个对象分别是什么，为什么需要 `socketio.WSGIApp`。
2. 扩展初始化顺序为什么重要（数据库、redis、celery、蓝图等）。
3. 三类 API 前缀（`/console/api`、`/api`、`/v1`）分别服务谁。

### 动手任务
- 在本地为一个扩展的 `init_app` 增加调试日志，观察启动顺序。
- 跟踪 `ext_blueprints` 的注册过程，记录所有 blueprint 的 url_prefix。

### 验收标准
- 你能独立解释“请求进入 Flask 之前，应用被做了哪些初始化”。

---

## Level 2：接口层组织与权限模型（建议 2~4 小时）

### 目标
- 理解 Controller 分层、路由注册和装饰器权限机制。

### 最小阅读
- [api/controllers/console/__init__.py](../api/controllers/console/__init__.py)
- [api/controllers/web/__init__.py](../api/controllers/web/__init__.py)
- [api/controllers/service_api/__init__.py](../api/controllers/service_api/__init__.py)
- [api/controllers/console/app/completion.py](../api/controllers/console/app/completion.py)

### 你要回答的问题
1. console/web/service_api 的用户身份分别是什么。
2. `@setup_required`、`@login_required`、`@get_app_model` 在调用链中的职责。
3. pydantic payload 校验与 HTTP 错误如何映射。

### 动手任务
- 选择一个现有接口，从 route 装饰器一路跟到 service 调用。
- 找出一个 stop 类接口（例如 task stop），理解其幂等与权限边界。

### 验收标准
- 你能用 3~5 句话描述一个 API 从“进控制器到出响应”的过程。

---

## Level 3：统一生成入口（AppGenerateService）与模式分发（建议 3~4 小时）

### 目标
- 看懂所有 AppMode 是如何汇聚到统一入口再分发执行的。

### 最小阅读
- [api/services/app_generate_service.py](../api/services/app_generate_service.py)
- [api/core/app/entities/app_invoke_entities.py](../api/core/app/entities/app_invoke_entities.py)
- [api/core/app/apps/chat/app_generator.py](../api/core/app/apps/chat/app_generator.py)
- [api/core/app/apps/workflow/app_generator.py](../api/core/app/apps/workflow/app_generator.py)

### 你要回答的问题
1. 为什么 `AppGenerateService.generate()` 是核心汇聚点。
2. streaming 与 blocking 的分叉点在哪里。
3. rate limit、quota、workflow task 异步投递在哪一层处理。

### 动手任务
- 以 `AppMode.CHAT` 与 `AppMode.WORKFLOW` 为例，画两条对照调用链。
- 解释 on_subscribe 延迟投递任务的意义（尤其是 SSE 场景）。

### 验收标准
- 你能准确指出“请求是在同步执行还是交给异步任务”由哪段逻辑决定。

---

## Level 4：Chat 主链路（Prompt / 记忆 / RAG / 模型调用）（建议 3~5 小时）

### 目标
- 掌握 Chat 路径中最关键的业务流程与可扩展点。

### 最小阅读
- [api/core/app/apps/chat/app_runner.py](../api/core/app/apps/chat/app_runner.py)
- [api/core/memory/token_buffer_memory.py](../api/core/memory/token_buffer_memory.py)
- [api/core/rag/retrieval/dataset_retrieval.py](../api/core/rag/retrieval/dataset_retrieval.py)
- [api/core/model_manager.py](../api/core/model_manager.py)

### 你要回答的问题
1. 用户 query 如何进入 prompt 组织。
2. 对话记忆如何参与上下文构建。
3. 数据集检索结果如何注入最终 prompt。
4. 最终模型调用和结果流式回传在哪里完成。

### 动手任务
- 在关键节点打日志：输入、检索结果、最终 prompt token 估算、模型输出。
- 关闭 dataset 配置，观察执行路径变化。

### 验收标准
- 你可以解释“为什么同一个 query 在开关 RAG 后结果不同”。

---

## Level 5：Workflow 引擎与 Graph Runtime（建议 4~6 小时）

### 目标
- 看懂 workflow graph 初始化、node 工厂、运行时变量池和事件流。

### 最小阅读
- [api/core/app/apps/workflow/app_runner.py](../api/core/app/apps/workflow/app_runner.py)
- [api/core/workflow/workflow_entry.py](../api/core/workflow/workflow_entry.py)
- [api/core/workflow/node_factory.py](../api/core/workflow/node_factory.py)
- [api/core/workflow/node_runtime.py](../api/core/workflow/node_runtime.py)
- [api/core/workflow/variable_pool_initializer.py](../api/core/workflow/variable_pool_initializer.py)

### 你要回答的问题
1. 默认 root node 是如何解析的。
2. variable pool 在 workflow 执行中扮演什么角色。
3. GraphEngine layer（限流、可观测、配额）如何叠加。
4. single-step / single-loop 调试是怎么做到的。

### 动手任务
- 跟一条真实 workflow run，记录 node start/finish 事件序列。
- 尝试只跑一个节点（single node run），对比全流程运行差异。

### 验收标准
- 你能清晰说出 workflow 的“初始化 -> 执行 -> 事件 -> 持久化”闭环。

---

## Level 6：异步执行、任务编排与可观测（建议 2~4 小时）

### 目标
- 理解 worker 如何消费任务，SSE 如何与后台任务协作。

### 最小阅读
- [api/celery_entrypoint.py](../api/celery_entrypoint.py)
- [api/tasks](../api/tasks)
- [api/schedule](../api/schedule)
- [api/core/app/workflow/layers](../api/core/app/workflow/layers)
- [api/extensions/ext_otel.py](../api/extensions/ext_otel.py)

### 你要回答的问题
1. 哪些执行走同步，哪些走 Celery。
2. workflow run 的状态数据在哪里落库，如何追踪。
3. OTel trace id 是怎样打到响应头里的。

### 动手任务
- 跑一个 streaming workflow，请求期间观察 worker 与 api 日志。
- 捕获一次失败执行，定位失败节点并回溯上游输入。

### 验收标准
- 你可以独立定位“某一次执行为什么失败”。

---

## Level 7：Web 前端调用链与调试面板（建议 3~5 小时）

### 目标
- 把前端触发路径与后端执行路径完全对上。

### 最小阅读
- [web/app/layout.tsx](../web/app/layout.tsx)
- [web/service/base.ts](../web/service/base.ts)
- [web/service/debug.ts](../web/service/debug.ts)
- [web/service/workflow.ts](../web/service/workflow.ts)
- [web/app/components/app/configuration/debug/debug-with-single-model/index.tsx](../web/app/components/app/configuration/debug/debug-with-single-model/index.tsx)
- [web/app/components/workflow-app/hooks/use-workflow-run.ts](../web/app/components/workflow-app/hooks/use-workflow-run.ts)

### 你要回答的问题
1. API_PREFIX / PUBLIC_API_PREFIX 分别对应后端哪组路由。
2. `ssePost` 如何解析后端 event stream。
3. workflow run 停止动作如何从前端传到后端任务控制。

### 动手任务
- 从调试面板发起一次 chat 请求，沿前端函数调用链追到后端 controller。
- 从 workflow 面板发起一次 run，沿事件回调追踪 UI 状态变化。

### 验收标准
- 你能把“页面动作 -> service 方法 -> 后端接口 -> 核心执行器”说成一条完整链路。

---

## Level 8：扩展点实战（建议 4~6 小时）

### 目标
- 具备对 Dify 做定制开发的能力（节点、工具、接口、策略）。

### 推荐阅读
- [api/core/workflow/nodes](../api/core/workflow/nodes)
- [api/core/tools](../api/core/tools)
- [api/core/plugin](../api/core/plugin)
- [api/providers](../api/providers)
- [api/controllers/console](../api/controllers/console)

### 实战题（至少做 1 个）
1. 新增一个 workflow node（最小功能：输入字符串，输出处理结果）。
2. 新增一个 console 调试接口，并在 web 端接入一个按钮调用。
3. 扩展一个 tool provider，并让 workflow/tool 节点可调用。

### 验收标准
- 你的改动能从 Web 触发，并在 API/Worker 日志里完整观察到。

---

## 建议学习节奏

- 周期 1（1~3 天）：Level 0~2，建立“启动 + 路由 +权限”认知。
- 周期 2（3~5 天）：Level 3~5，打通“生成服务 + Chat + Workflow 引擎”。
- 周期 3（2~4 天）：Level 6~8，完成“异步追踪 + 前后端联动 + 扩展实战”。

---

## 最终毕业标准

完成后，你应该能做到：
1. 独立定位一次请求的全链路执行路径。
2. 独立定位一次 workflow 失败原因并修复。
3. 独立完成一次小型功能扩展（至少跨 API 与 Web 两层）。

如果你愿意，我可以在下一步给你做一版“7 天冲刺版”计划：每天只看 6~8 个文件，并配好每天的实践任务与验收 checklist。
