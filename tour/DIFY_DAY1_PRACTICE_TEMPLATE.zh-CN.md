# Dify Day 1 实操模板（日志打点 + 一键检查）

目标：
- 用最小改动看清 Day 1 的主链路。
- 不改业务逻辑，只加可回滚的调试日志。
- 用一组命令快速检查环境是否可用。

对应学习材料：
- [DIFY_LEVEL_TOUR_3DAY.zh-CN.md](./DIFY_LEVEL_TOUR_3DAY.zh-CN.md)
- [DIFY_LEVEL_TOUR_BREAKDOWN.zh-CN.md](./DIFY_LEVEL_TOUR_BREAKDOWN.zh-CN.md)

---

## 1. Day 1 输出目标

今天结束前，你至少要拿到 3 个产物：
- 一张启动装配时序图（app -> extensions -> blueprints）。
- 一条 chat 请求的入口链路（controller -> service -> generator）。
- 一份启动检查结果（服务状态 + 日志关键字）。

---

## 2. 推荐日志打点位置（最小侵入）

建议只打 5 处，全部都是“入口层”和“分发层”，避免在深层节点泛滥打点。

### 打点 1：应用创建完成
文件：
- [../api/app_factory.py](../api/app_factory.py)

位置：
- `create_app()` 返回前。

建议日志内容：
- app 创建完成时间。
- DEBUG 是否开启。

示例：
```python
logger.info("[DAY1] create_app done, debug=%s", dify_config.DEBUG)
```

### 打点 2：扩展初始化顺序
文件：
- [../api/app_factory.py](../api/app_factory.py)

位置：
- `initialize_extensions()` 的 `for ext in extensions:` 循环里。

建议日志内容：
- 当前 extension 名称。
- 是否启用。
- 耗时。

示例：
```python
logger.info("[DAY1] ext=%s enabled=%s", short_name, is_enabled)
```

### 打点 3：Blueprint 注册顺序
文件：
- [../api/extensions/ext_blueprints.py](../api/extensions/ext_blueprints.py)

位置：
- 每个 `app.register_blueprint(...)` 前后。

建议日志内容：
- blueprint 名称。
- prefix。

示例：
```python
app.logger.info("[DAY1] register blueprint=console prefix=/console/api")
```

### 打点 4：控制器入口参数
文件：
- [../api/controllers/console/app/completion.py](../api/controllers/console/app/completion.py)

位置：
- `ChatMessageApi.post()` 里调用 `AppGenerateService.generate(...)` 之前。

建议日志内容：
- app_id。
- response_mode。
- conversation_id 是否存在。

示例：
```python
logger.info(
    "[DAY1] chat request app_id=%s mode=%s has_conversation=%s",
    app_model.id,
    args_model.response_mode,
    bool(args_model.conversation_id),
)
```

### 打点 5：统一分发入口
文件：
- [../api/services/app_generate_service.py](../api/services/app_generate_service.py)

位置：
- `generate()` 进入后，`match effective_mode:` 前。

建议日志内容：
- app_id。
- effective_mode。
- streaming。
- invoke_from。

示例：
```python
logger.info(
    "[DAY1] generate app_id=%s mode=%s streaming=%s invoke_from=%s",
    app_model.id,
    effective_mode,
    streaming,
    invoke_from,
)
```

---

## 3. 一键检查清单（命令版）

下面是一组 Day 1 的“最小可执行”检查命令，按顺序执行。

```bash
set -e

# 1) 进入仓库根目录
cd /home/SENSETIME/fengxiaohui/agent_design/dify

# 2) 关键脚本存在性检查
for f in dev/setup dev/start-docker-compose dev/start-api dev/start-web dev/start-worker; do
  test -f "$f" && echo "OK script: $f" || (echo "MISSING script: $f" && exit 1)
done

# 3) middleware 启动
./dev/start-docker-compose

# 4) 启动 API / WEB / WORKER（如果你习惯多终端，可分开执行）
# 这里只做可执行提示，不在同一 shell 常驻运行
echo "Run in separate terminals:"
echo "  ./dev/start-api"
echo "  ./dev/start-web"
echo "  ./dev/start-worker"

# 5) 端口监听检查（3000 web, 5001 api）
ss -lntp | rg '(:3000|:5001)' || true

# 6) docker 服务状态检查
(cd docker && docker compose ps)

# 7) 最近日志关键字检查（可重复执行）
rg -n "Loaded ext_|register blueprint|Finished create_app|DAY1" api -S || true

echo "Day1 quick check finished"
```

---

## 4. Day 1 勾选式检查表

### 启动与环境
- [ ] middleware 已启动。
- [ ] API 已启动。
- [ ] WEB 已启动。
- [ ] WORKER 已启动。

### 链路确认
- [ ] 我看到了 extension 初始化顺序日志。
- [ ] 我看到了 blueprint 注册日志。
- [ ] 我看到了 chat 控制器入口日志。
- [ ] 我看到了 generate 分发入口日志。

### 产出
- [ ] 我画出了“启动装配时序图”。
- [ ] 我写出了“chat 请求入口链路”。
- [ ] 我记录了至少 1 个疑问点与明天验证动作。

---

## 5. 回滚与清理

Day 1 完成后，建议把临时日志打点整理为 2 类：
- 保留：高价值结构化日志（例如 mode、streaming、app_id）。
- 删除：一次性排查日志（例如大量重复调试打印）。

建议提交前执行：
- 统一检索 `"[DAY1]"`。
- 确认是否保留或删除。

---

## 6. 明天衔接（Day 2）

进入 Day 2 前，你要能回答：
1. 请求从哪个 controller 进入。
2. 请求在哪个 service 做 mode 分发。
3. streaming 为什么会走到异步任务。

如果这 3 条都能讲清，就可以进入 Chat 与 Workflow 双主链阅读。
