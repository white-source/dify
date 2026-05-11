# Dify 源码 Tour 3 天速通版

目标：3 天内打通 Dify 最核心执行链路，不追求全覆盖，只追求可定位、可解释、可修改。

适合人群：
- 已能本地启动 Dify。
- 希望尽快具备读链路和改功能能力。

每日建议时长：2~3 小时。

---

## Day 1：启动装配 + 路由入口 + 统一生成入口

### 今日目标
- 看懂 API 是如何启动、如何挂载路由、如何进入生成主流程。

### 必读文件（10 个）
- [../api/app.py](../api/app.py)
- [../api/app_factory.py](../api/app_factory.py)
- [../api/extensions/ext_blueprints.py](../api/extensions/ext_blueprints.py)
- [../api/controllers/console/__init__.py](../api/controllers/console/__init__.py)
- [../api/controllers/web/__init__.py](../api/controllers/web/__init__.py)
- [../api/controllers/service_api/__init__.py](../api/controllers/service_api/__init__.py)
- [../api/controllers/console/app/completion.py](../api/controllers/console/app/completion.py)
- [../api/services/app_generate_service.py](../api/services/app_generate_service.py)
- [../api/celery_entrypoint.py](../api/celery_entrypoint.py)
- [../api/README.md](../api/README.md)

### 今日任务（可打勾）
- [ ] 画出 create_app 初始化顺序。
- [ ] 列出 3 组路由前缀与角色：console / web / service_api。
- [ ] 从 chat-messages 路由追到 AppGenerateService.generate。
- [ ] 标注 streaming 与 blocking 分叉点。

### 今日输出
- [ ] 一页入口链路图：HTTP -> Controller -> Service -> Generator。

### 自测问题
- [ ] 为什么一个统一入口可以支撑多个 AppMode？
- [ ] streaming 分支为什么常常和异步任务一起出现？

---

## Day 2：Chat 与 Workflow 核心执行链路

### 今日目标
- 打通 Chat 执行与 Workflow 执行两条主链。

### 必读文件（9 个）
- [../api/core/app/apps/chat/app_runner.py](../api/core/app/apps/chat/app_runner.py)
- [../api/core/memory/token_buffer_memory.py](../api/core/memory/token_buffer_memory.py)
- [../api/core/rag/retrieval/dataset_retrieval.py](../api/core/rag/retrieval/dataset_retrieval.py)
- [../api/core/model_manager.py](../api/core/model_manager.py)
- [../api/core/app/apps/workflow/app_runner.py](../api/core/app/apps/workflow/app_runner.py)
- [../api/core/workflow/workflow_entry.py](../api/core/workflow/workflow_entry.py)
- [../api/core/workflow/node_factory.py](../api/core/workflow/node_factory.py)
- [../api/core/workflow/node_runtime.py](../api/core/workflow/node_runtime.py)
- [../api/core/workflow/variable_pool_initializer.py](../api/core/workflow/variable_pool_initializer.py)

### 今日任务（可打勾）
- [ ] 画 Chat 链路：输入 -> memory -> retrieval -> prompt -> model invoke。
- [ ] 找到 Workflow root node 解析逻辑。
- [ ] 找到 variable pool 初始化和节点输入注入点。
- [ ] 找到 GraphEngine layer 叠加点（执行限制、配额、观测）。

### 今日输出
- [ ] 两张对照图：Chat 主链 vs Workflow 主链。

### 自测问题
- [ ] 为什么 Chat 与 Workflow 都能走统一生成入口，但执行器不同？
- [ ] Workflow 的事件流对调试有什么价值？

---

## Day 3：前后端对齐 + 异步任务 + 故障定位

### 今日目标
- 从页面动作出发，串到后端执行与 worker，形成完整闭环。

### 必读文件（8 个）
- [../web/service/base.ts](../web/service/base.ts)
- [../web/service/debug.ts](../web/service/debug.ts)
- [../web/service/workflow.ts](../web/service/workflow.ts)
- [../web/app/components/app/configuration/debug/debug-with-single-model/index.tsx](../web/app/components/app/configuration/debug/debug-with-single-model/index.tsx)
- [../web/app/components/workflow-app/hooks/use-workflow-run.ts](../web/app/components/workflow-app/hooks/use-workflow-run.ts)
- [../api/tasks](../api/tasks)
- [../api/core/app/workflow/layers](../api/core/app/workflow/layers)
- [../api/extensions/ext_otel.py](../api/extensions/ext_otel.py)

### 今日任务（可打勾）
- [ ] 从前端发起一次 chat debug，请求追踪到后端处理点。
- [ ] 从前端发起一次 workflow run，追踪到 worker 执行点。
- [ ] 追踪一次 stop 请求完整路径。
- [ ] 捕获一次失败执行，定位失败节点并回溯输入。

### 今日输出
- [ ] 前后端映射表：页面动作 -> service 函数 -> API 路由 -> 执行器。
- [ ] 一份失败案例复盘（失败点、根因、修复建议）。

### 自测问题
- [ ] 为什么需要 worker 与 API 协同而不是全同步执行？
- [ ] 哪些信息最关键用于生产故障定位？

---

## 3 天完成标准

完成后你至少应满足：
- [ ] 我能讲清 chat 请求全链路。
- [ ] 我能讲清 workflow run 全链路。
- [ ] 我能从报错快速定位到 controller / service / runner / node 的具体层级。
- [ ] 我能做一个最小改动并验证（例如日志增强、参数校验、错误处理）。

---

## 建议的最小改动练手题

三选一即可：
- [ ] 在生成入口增加一条结构化日志，带 app_id、mode、streaming 字段。
- [ ] 在某个 controller 增加更明确的参数错误提示。
- [ ] 在 workflow 某层增加失败上下文补充，便于排查。

---

## 与完整版文档的关系

- 总览版： [DIFY_LEVEL_TOUR.zh-CN.md](./DIFY_LEVEL_TOUR.zh-CN.md)
- 拆解版： [DIFY_LEVEL_TOUR_BREAKDOWN.zh-CN.md](./DIFY_LEVEL_TOUR_BREAKDOWN.zh-CN.md)
- 速通版：当前文件
