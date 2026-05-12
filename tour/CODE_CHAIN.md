Read [](file:///home/SENSETIME/fengxiaohui/agent_design/dify)

Read [](file:///home/SENSETIME/fengxiaohui/agent_design/dify/api)

Read [](file:///home/SENSETIME/fengxiaohui/agent_design/dify/web)

Read [](file:///home/SENSETIME/fengxiaohui/agent_design/dify/api/core)

Read [](file:///home/SENSETIME/fengxiaohui/agent_design/dify/web/app)

Read [](file:///home/SENSETIME/fengxiaohui/agent_design/dify/api/core/app)

Read [](file:///home/SENSETIME/fengxiaohui/agent_design/dify/api/controllers)

## 📁 Dify 源码目录结构全景

---

## 🏗️ 顶层结构（项目级）

```
dify/
├── api/                    # ⭐ 后端核心（Python Flask）
├── web/                    # ⭐ 前端核心（TypeScript/React Next.js）
├── packages/               # 共享包和工具库
├── sdks/                   # 官方 SDK（Python、JS）
├── tour/                   # 📚 学习资料（我们的文档）
├── docker/                 # Docker 配置和工具脚本
├── docs/                   # 项目文档
├── e2e/                    # 端到端测试
├── dev/                    # 开发工具和脚本
├── images/                 # 图片资源
├── scripts/                # 项目脚本
└── Makefile, package.json  # 项目配置
```

---

## 🔷 后端目录深度图（api/）

### 一级分类

```
api/
├── 📌 核心业务层
│   ├── app_factory.py          ← 应用初始化（第一个启动点）
│   ├── app.py                  ← Flask 应用主文件
│   ├── celery_entrypoint.py    ← Celery Worker 入口
│   └── dify_app.py             ← Dify 应用包装类
│
├── 🎮 controllers/             ← HTTP 路由层（接收请求）
│   ├── console/                ← 控制台 API（主要业务）
│   │   ├── app/
│   │   │   ├── completion.py   ← ⭐ Chat/Completion 接口（核心）
│   │   │   ├── workflow.py     ← ⭐ Workflow 接口
│   │   │   └── ...
│   │   ├── datasets/           ← 知识库管理
│   │   ├── tools/              ← 工具管理
│   │   └── ...
│   ├── service_api/            ← 服务 API（外部调用）
│   ├── web/                    ← Web 页面路由
│   └── ...
│
├── 🏢 services/                ← 业务逻辑层
│   ├── app_generate_service.py ← ⭐⭐⭐ 统一生成服务（最核心）
│   ├── app_service.py          ← 应用管理服务
│   └── ...
│
├── ⚙️ core/                    ← 执行引擎（Dify 核心）
│   ├── app/
│   │   ├── app_runner.py       ← ⭐ 应用运行器基类
│   │   ├── apps/
│   │   │   ├── chat_app_runner.py      ← Chat 执行引擎
│   │   │   ├── workflow_app_runner.py  ← Workflow 执行引擎
│   │   │   └── ...
│   │   └── ...
│   │
│   ├── workflow/               ← ⭐ Workflow 核心
│   │   ├── workflow_entry.py   ← Workflow 入口
│   │   ├── node_factory.py     ← 节点工厂（创建各类节点）
│   │   ├── node_runtime.py     ← 节点运行时
│   │   ├── variable_pool_initializer.py ← 变量池初始化
│   │   ├── nodes/              ← 各类节点实现
│   │   │   ├── llm_node.py
│   │   │   ├── tool_node.py
│   │   │   ├── knowledge_retrieval_node.py
│   │   │   └── ...
│   │   └── ...
│   │
│   ├── rag/                    ← ⭐ RAG / 知识库检索
│   │   ├── retrieval/
│   │   │   ├── dataset_retrieval.py  ← 数据集检索（向量库查询）
│   │   │   └── ...
│   │   └── ...
│   │
│   ├── memory/                 ← ⭐ 对话记忆管理
│   │   ├── token_buffer_memory.py   ← 动态内存窗口
│   │   └── ...
│   │
│   ├── prompt/                 ← 提示词处理
│   │   ├── prompt.py           ← 提示词组装
│   │   └── ...
│   │
│   ├── model_manager.py        ← LLM 模型管理
│   ├── provider_manager.py     ← 模型供应商管理（OpenAI、Claude 等）
│   │
│   ├── tools/                  ← 工具集成
│   │   ├── builtin_tools/      ← 内置工具（Web 搜索等）
│   │   └── ...
│   │
│   ├── agent/                  ← Agent 框架
│   ├── llm_generator/          ← LLM 生成器
│   ├── logging/                ← 日志系统
│   ├── mcp/                    ← MCP 协议支持
│   └── ...
│
├── 💾 models/                  ← 数据模型 / ORM
│   ├── db.py                   ← SQLAlchemy 基类
│   ├── account.py              ← 账户模型
│   ├── app.py                  ← 应用模型
│   ├── dataset.py              ← 数据集模型
│   ├── workflow.py             ← Workflow 模型
│   └── ...
│
├── 🔌 configs/                 ← 配置管理
│   ├── config.py               ← 环境配置加载
│   └── ...
│
├── 📦 providers/               ← 模型供应商实现
│   ├── openai_provider.py
│   ├── anthropic_provider.py
│   └── ...
│
├── 🔐 repositories/            ← 数据访问层（DAO）
│   ├── app_repo.py
│   ├── workflow_repo.py
│   └── ...
│
├── 🚀 tasks/                   ← Celery 异步任务
│   ├── celery_tasks.py
│   └── ...
│
├── 📝 commands/                ← CLI 命令
├── 🔧 extensions/              ← 扩展点
├── 🎭 enums/                   ← 枚举常量
└── 🧪 tests/                   ← 后端单元测试
```

---

## 🔶 前端目录深度图（web/）

### 一级分类

```
web/
├── 📌 核心应用
│   ├── app/                    ← Next.js 应用根目录
│   │   ├── (commonLayout)/     ← 通用布局
│   │   ├── account/            ← 账户相关页面
│   │   ├── signin/             ← 登录页
│   │   ├── signup/             ← 注册页
│   │   ├── install/            ← 初始化页
│   │   └── ...
│   │
│   ├── components/             ← React 组件库
│   │   ├── app/                ← 应用相关组件
│   │   │   ├── configuration/  ← 配置面板
│   │   │   │   ├── debug/      ← ⭐ 调试面板
│   │   │   │   │   └── debug-with-single-model/
│   │   │   │   │       └── index.tsx  ← ⭐ Debug Chat 入口
│   │   │   │   ├── workflow/   ← Workflow 配置
│   │   │   │   └── ...
│   │   │   ├── chat/           ← Chat 组件
│   │   │   └── ...
│   │   ├── base/               ← 基础组件（Button、Input 等）
│   │   └── ...
│   │
│   ├── service/                ← 前端服务层（HTTP 客户端）
│   │   ├── debug.ts            ← ⭐ 调试服务（发起请求）
│   │   ├── apps.ts             ← 应用服务
│   │   ├── workflows.ts        ← Workflow 服务
│   │   ├── base.ts             ← HTTP 基类
│   │   └── ...
│   │
│   ├── hooks/                  ← React Hooks
│   │   ├── useChat.ts          ← Chat Hook
│   │   ├── useWorkflow.ts      ← Workflow Hook
│   │   └── ...
│   │
│   ├── types/                  ← TypeScript 类型定义
│   │   ├── app.ts
│   │   ├── workflow.ts
│   │   └── ...
│   │
│   ├── utils/                  ← 工具函数
│   │   ├── api-url.ts          ← API 路径生成
│   │   └── ...
│   │
│   ├── i18n/                   ← 国际化
│   ├── themes/                 ← 主题配置
│   ├── assets/                 ← 静态资源
│   ├── public/                 ← 公共文件
│   │
│   ├── next.config.ts          ← Next.js 配置
│   ├── tsconfig.json           ← TypeScript 配置
│   └── package.json            ← 依赖配置
│
├── 🧪 __tests__/               ← 前端单元测试
├── 📖 docs/                    ← 前端文档
└── 🔧 docker/                  ← Docker 配置
```

---

## 🎯 核心文件快速定位表

| 功能需求 | 文件位置 | 层级 | 说明 |
|---------|---------|-----|------|
| **Chat 请求入口** | `web/app/components/app/configuration/debug/debug-with-single-model/index.tsx` | 页面 | 前端 UI，用户输入地 |
| **Chat 发起请求** | `web/service/debug.ts` | Service | 构造 HTTP 请求头 |
| **API 接收请求** | `api/controllers/console/app/completion.py` | Controller | 权限验证、参数处理 |
| **统一分发** | `api/services/app_generate_service.py` | Service | ⭐ 最核心，决定 Chat/Workflow |
| **Chat 执行** | `api/core/app/apps/chat_app_runner.py` | Runner | 执行 Chat 业务逻辑 |
| **Workflow 执行** | `api/core/app/apps/workflow_app_runner.py` | Runner | 执行 Workflow 业务逻辑 |
| **对话记忆** | `api/core/memory/token_buffer_memory.py` | Core | Chat 的上下文管理 |
| **RAG 检索** | `api/core/rag/retrieval/dataset_retrieval.py` | Core | 知识库向量检索 |
| **提示词组装** | `api/core/prompt/prompt.py` | Core | 拼接系统+用户+历史消息 |
| **工作流节点** | `api/core/workflow/nodes/*.py` | Core | LLM、Tool、Knowledge 等节点 |
| **模型管理** | `api/core/model_manager.py` | Core | LLM 模型初始化 |
| **数据模型** | `api/models/app.py, workflow.py` | Model | ORM 定义 |
| **异步任务** | `api/celery_entrypoint.py` | Task | Worker 处理长任务 |

---

## 📊 数据流向 & 文件关系

### Chat 完整链路

```
前端 UI
  ↓
[index.tsx] 用户输入
  ↓
[debug.ts] 构造 HTTP 请求（X-External-Trace-ID 请求头）
  ↓
API 后端
  ↓
[completion.py] 收请求 → 读请求头 → 权限验证
  ↓
[app_generate_service.py] 分发（Chat 还是 Workflow？）
  ↓
[chat_app_runner.py] Chat 执行
  ├─ [token_buffer_memory.py] 加载对话历史
  ├─ [prompt.py] 组装提示词
  ├─ [dataset_retrieval.py] RAG 检索
  ├─ [model_manager.py] 调用 LLM
  └─ [logging/] 日志记录
  ↓
SSE 事件流 → 前端
  ↓
[index.tsx] 显示结果
```

---

## 🏛️ 架构分层总结

| 层级 | 位置 | 职责 | 关键文件 |
|-----|------|------|---------|
| **表现层** | `web/app/components` | UI 组件、用户交互 | `index.tsx` |
| **服务层** | `web/service/` | HTTP 通信、参数序列化 | `debug.ts`, `base.ts` |
| **API 层** | `api/controllers/` | 路由、权限、参数验证 | `completion.py` |
| **业务层** | `api/services/` | 核心业务逻辑、分发 | `app_generate_service.py` |
| **执行层** | `api/core/app/apps/` | Chat/Workflow 引擎 | `chat_app_runner.py`, `workflow_app_runner.py` |
| **功能层** | `api/core/` | RAG、提示词、记忆、工具 | `memory/`, `rag/`, `prompt/`, `tools/` |
| **数据层** | `api/models/` + `api/repositories/` | ORM + DAO | `app.py`, `workflow.py` |
| **基础层** | `api/configs/`, `api/enums/` | 配置、常量 | `config.py` |

---

## 🔑 关键子目录详解

### api/controllers/console/app/
```
这是最常改的地方（新增接口、修改请求处理）

├── completion.py       ← Chat/Completion 接口 （主要改这个）
├── workflow.py         ← Workflow 相关接口
├── chat_history.py     ← 对话历史接口
└── ...
```

### api/core/app/
```
应用执行引擎（改 Chat/Workflow 逻辑）

├── app_runner.py       ← 基类
├── apps/
│   ├── chat_app_runner.py      ← Chat 处理逻辑
│   ├── workflow_app_runner.py  ← Workflow 处理逻辑
│   └── ...
└── ...
```

### api/core/workflow/
```
Workflow 核心（改工作流功能）

├── workflow_entry.py           ← Workflow 启动
├── node_factory.py             ← 节点创建工厂
├── node_runtime.py             ← 节点执行时
├── variable_pool_initializer.py ← 变量管理
├── nodes/
│   ├── llm_node.py
│   ├── tool_node.py
│   ├── knowledge_retrieval_node.py
│   └── ...（各类专门节点）
└── ...
```

### web/app/components/app/
```
前端组件树（改 UI 界面）

├── configuration/      ← 应用配置面板
│   ├── debug/         ← 调试面板
│   ├── workflow/      ← Workflow 编辑器
│   └── ...
├── chat/              ← Chat 相关组件
└── ...
```

---

## 💡 常见改动场景 → 改哪些文件

| 场景 | 涉及文件 | 难度 |
|-----|---------|-----|
| 增加一个 Chat 参数（如 trace_id） | debug.ts → completion.py → app_generate_service.py | ⭐⭐ 中 |
| 新增一个 Debug UI 组件 | index.tsx + debug.ts | ⭐ 易 |
| 新增一个 Workflow 节点类型 | nodes/新建.py + node_factory.py | ⭐⭐⭐ 难 |
| 新增一个工具集成 | api/core/tools/ + providers/ | ⭐⭐⭐ 难 |
| 修改提示词组装逻辑 | api/core/prompt/prompt.py | ⭐⭐ 中 |
| 修改 RAG 检索逻辑 | api/core/rag/retrieval/*.py | ⭐⭐⭐ 难 |
| 新增一个 LLM 供应商 | api/providers/ + model_manager.py | ⭐⭐⭐ 难 |

---

## 🗺️ 导航建议

### 初学者路线（推荐）

1. **先看顶层**：理解 api/ 和 web/ 的分工
2. **再看请求链路**：Chat 请求从 index.tsx → completion.py 完整走一遍
3. **然后深入单个模块**：比如只读 completion.py，或只读 token_buffer_memory.py
4. **最后看执行引擎**：chat_app_runner.py 的完整逻辑

### 进阶学习路线

1. **架构核心**：app_generate_service.py（分发逻辑）
2. **执行层**：chat_app_runner.py + workflow_app_runner.py
3. **功能模块**：memory/ → rag/ → prompt/ → workflow/
4. **扩展点**：tools/ → providers/ → extensions/

---

## 📌 文件命名规律

- `*_service.py` - 业务服务层
- `*_runner.py` - 执行引擎
- `*_repo.py` 或 `*_repository.py` - 数据访问层
- `*_provider.py` - 第三方集成
- `*_node.py` - Workflow 节点
- `*_retriever.py` - 信息检索
- `.ts` / `.tsx` - TypeScript / React 组件

---

这份结构图可以帮你快速定位任何功能代码的位置！想深入哪个模块可以继续追问。🚀