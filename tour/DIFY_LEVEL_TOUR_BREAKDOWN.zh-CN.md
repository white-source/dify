# Dify 源码 Tour 拆解执行版（可打勾）

这份文档是 [DIFY_LEVEL_TOUR.zh-CN.md](./DIFY_LEVEL_TOUR.zh-CN.md) 的执行拆解版。
目标不是“看完”，而是“每天有产出、每级可验收”。

---

## 使用方式

- 每天最多 90~150 分钟。
- 每天只做 3 件事：读文件、跑链路、写结论。
- 每天结束必须产出 1 个记录：
  - 今天理解了什么。
  - 哪个点还不确定。
  - 下一步验证动作。

建议你在本目录新建一个学习日志（例如 `DAY01_NOTES.md`）。

---

## Day 1：跑通系统 + 画拓扑（Level 0）

### 阅读清单
- [../README.md](../README.md)
- [../api/README.md](../api/README.md)
- [../web/README.md](../web/README.md)
- [../docker/README.md](../docker/README.md)
- [../dev/start-docker-compose](../dev/start-docker-compose)
- [../dev/start-api](../dev/start-api)
- [../dev/start-web](../dev/start-web)
- [../dev/start-worker](../dev/start-worker)

### 动手清单
- [ ] 本地启动 middleware。
- [ ] 本地启动 api。
- [ ] 本地启动 web。
- [ ] 本地启动 worker。
- [ ] 打开页面，确认可进入初始化/登录流程。

### 输出物
- [ ] 一张运行拓扑图（web/api/redis/db/worker）。

### 验收问题
- [ ] 为什么 worker 不能省略？
- [ ] 哪个组件负责 SSE 返回？

---

## Day 2：启动流程与扩展注册（Level 1）

### 阅读清单
- [../api/app.py](../api/app.py)
- [../api/app_factory.py](../api/app_factory.py)
- [../api/extensions/ext_blueprints.py](../api/extensions/ext_blueprints.py)
- [../api/celery_entrypoint.py](../api/celery_entrypoint.py)

### 动手清单
- [ ] 从 `create_app()` 开始画初始化时序图。
- [ ] 列出 extensions 初始化顺序。
- [ ] 列出 blueprint -> url_prefix 对照表。

### 输出物
- [ ] `初始化时序图`（文本版也可）。

### 验收问题
- [ ] `socketio.WSGIApp` 在这里承担什么角色？
- [ ] 为什么扩展顺序可能影响功能正确性？

---

## Day 3：Controller 分层与权限装饰器（Level 2）

### 阅读清单
- [../api/controllers/console/__init__.py](../api/controllers/console/__init__.py)
- [../api/controllers/web/__init__.py](../api/controllers/web/__init__.py)
- [../api/controllers/service_api/__init__.py](../api/controllers/service_api/__init__.py)
- [../api/controllers/console/app/completion.py](../api/controllers/console/app/completion.py)

### 动手清单
- [ ] 选择一个 `chat-messages` 接口，顺着代码追到 service。
- [ ] 标出所有装饰器及其职责（setup/login/app_model/permission）。
- [ ] 记录请求参数校验与异常映射。

### 输出物
- [ ] `一个接口全链路笔记`（路由 -> 装饰器 -> service -> response）。

### 验收问题
- [ ] console 与 web 路由的用户身份模型有什么差异？

---

## Day 4：统一生成入口与模式分发（Level 3）

### 阅读清单
- [../api/services/app_generate_service.py](../api/services/app_generate_service.py)
- [../api/core/app/entities/app_invoke_entities.py](../api/core/app/entities/app_invoke_entities.py)
- [../api/core/app/apps/chat/app_generator.py](../api/core/app/apps/chat/app_generator.py)
- [../api/core/app/apps/workflow/app_generator.py](../api/core/app/apps/workflow/app_generator.py)

### 动手清单
- [ ] 画 `AppGenerateService.generate()` 的 `match/case` 分流图。
- [ ] 对比 `CHAT` 与 `WORKFLOW` 的 streaming 分支。
- [ ] 对比 streaming 与 blocking 的异同。

### 输出物
- [ ] `模式分发矩阵`：mode / 是否异步 / 返回形式 / 入口类。

### 验收问题
- [ ] on_subscribe 延迟投递任务解决了什么问题？

---

## Day 5：Chat 主链路（Level 4）

### 阅读清单
- [../api/core/app/apps/chat/app_runner.py](../api/core/app/apps/chat/app_runner.py)
- [../api/core/memory/token_buffer_memory.py](../api/core/memory/token_buffer_memory.py)
- [../api/core/rag/retrieval/dataset_retrieval.py](../api/core/rag/retrieval/dataset_retrieval.py)
- [../api/core/model_manager.py](../api/core/model_manager.py)

### 动手清单
- [ ] 找到 prompt 组装点。
- [ ] 找到 memory 注入点。
- [ ] 找到 dataset 检索与上下文拼接点。
- [ ] 找到模型调用与结果处理点。

### 输出物
- [ ] `Chat 执行序列`（输入 -> 检索 -> prompt -> invoke -> output）。

### 验收问题
- [ ] 关闭 RAG 后，路径和结果有哪些可预期变化？

---

## Day 6：Workflow 引擎核心（Level 5）

### 阅读清单
- [../api/core/app/apps/workflow/app_runner.py](../api/core/app/apps/workflow/app_runner.py)
- [../api/core/workflow/workflow_entry.py](../api/core/workflow/workflow_entry.py)
- [../api/core/workflow/node_factory.py](../api/core/workflow/node_factory.py)
- [../api/core/workflow/node_runtime.py](../api/core/workflow/node_runtime.py)
- [../api/core/workflow/variable_pool_initializer.py](../api/core/workflow/variable_pool_initializer.py)

### 动手清单
- [ ] 找到 root node 的决定逻辑。
- [ ] 梳理 variable pool 初始化与更新。
- [ ] 梳理 GraphEngine layer 的叠加点。
- [ ] 跟一条 workflow run 的 node 事件。

### 输出物
- [ ] `Workflow 闭环图`：init -> run -> event -> persistence。

### 验收问题
- [ ] single-step / single-loop 调试如何实现？

---

## Day 7：前后端链路对齐（Level 6 + 7）

### 阅读清单
- [../web/app/layout.tsx](../web/app/layout.tsx)
- [../web/service/base.ts](../web/service/base.ts)
- [../web/service/debug.ts](../web/service/debug.ts)
- [../web/service/workflow.ts](../web/service/workflow.ts)
- [../web/app/components/app/configuration/debug/debug-with-single-model/index.tsx](../web/app/components/app/configuration/debug/debug-with-single-model/index.tsx)
- [../web/app/components/workflow-app/hooks/use-workflow-run.ts](../web/app/components/workflow-app/hooks/use-workflow-run.ts)
- [../api/celery_entrypoint.py](../api/celery_entrypoint.py)
- [../api/tasks](../api/tasks)

### 动手清单
- [ ] 在页面发起一次 chat debug，追到后端接口。
- [ ] 在页面发起一次 workflow run，追到 worker 任务执行。
- [ ] 找到 stop run 请求的完整路径。
- [ ] 对齐前端事件回调与后端 SSE 事件。

### 输出物
- [ ] `前后端对照表`：前端函数 -> 接口 -> 后端入口 -> 执行器。

### 验收问题
- [ ] 为什么有的请求是同步返回，有的先返回任务再流式消费？

---

## Day 8~10：扩展实战（Level 8，可选）

### 选题三选一
- [ ] 新增一个 workflow node。
- [ ] 新增一个 console 调试接口并接入 web。
- [ ] 新增一个 tool provider 并在节点中调用。

### 推荐阅读
- [../api/core/workflow/nodes](../api/core/workflow/nodes)
- [../api/core/tools](../api/core/tools)
- [../api/core/plugin](../api/core/plugin)
- [../api/providers](../api/providers)
- [../api/controllers/console](../api/controllers/console)

### 交付标准
- [ ] 能从页面触发。
- [ ] 能在 API 日志中看到请求流。
- [ ] 能在 worker 日志中看到执行流。
- [ ] 有最小测试或最小回归验证步骤。

---

## 速查索引（按问题找入口）

### 我想知道“请求怎么进来的”
- [../api/extensions/ext_blueprints.py](../api/extensions/ext_blueprints.py)
- [../api/controllers/console/__init__.py](../api/controllers/console/__init__.py)
- [../api/controllers/web/__init__.py](../api/controllers/web/__init__.py)

### 我想知道“为什么走异步”
- [../api/services/app_generate_service.py](../api/services/app_generate_service.py)
- [../api/celery_entrypoint.py](../api/celery_entrypoint.py)
- [../api/tasks](../api/tasks)

### 我想知道“workflow 怎么跑的”
- [../api/core/app/apps/workflow/app_runner.py](../api/core/app/apps/workflow/app_runner.py)
- [../api/core/workflow/workflow_entry.py](../api/core/workflow/workflow_entry.py)
- [../api/core/workflow/node_factory.py](../api/core/workflow/node_factory.py)

### 我想知道“前端怎么触发接口”
- [../web/service/base.ts](../web/service/base.ts)
- [../web/service/debug.ts](../web/service/debug.ts)
- [../web/service/workflow.ts](../web/service/workflow.ts)

---

## 毕业 Checklist

- [ ] 我可以独立说出 chat 请求的全链路。
- [ ] 我可以独立说出 workflow run 的全链路。
- [ ] 我可以独立定位一次执行失败点。
- [ ] 我可以做一次最小功能扩展并跑通。

完成以上 4 条，就不是“会用 Dify”，而是“能改 Dify”。
