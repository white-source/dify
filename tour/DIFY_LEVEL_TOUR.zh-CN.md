# Dify 源码分级学习 Tour（Level Guide）

这份 Tour 目标是：按“先跑通、再看懂、再改造”的路径，逐步掌握 Dify。

学习建议：
- 每个 Level 先完成“最小阅读”，再做“动手任务”。
- 不追求一次读完，追求每一级都能回答“这个层是怎么工作的”。
- 估算总时长：20~35 小时（含实践）。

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
