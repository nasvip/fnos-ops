# 规矩变更日志

> 格式：`## YYYY-MM-DD` + 每条 `- [编号] 改了什么 · 为什么 · 谁定的`
> 规矩新增或修改**必须**在此登记；不登记视为未生效。

---

## 2026-12-01 · 代理网关变更 + 台账自动同步

- [RULES-03 §5] **代理网关从 `smbox`（`10.0.0.11`）改为主路由 `10.0.0.10`（OpenWrt + open-box 插件，透明代理 TProxy）**；同时**废除**「容器/构建需配 `HTTP_PROXY=http://10.0.0.11:8888`」的写法 —— 实测宿主与容器均自动走透明分流（`google=204`、出口海外 IPv6、`baidu=200`，且 7890/7891/7895/1080/8888 均无显式代理端口）。 · 老板变更网络架构后实测取证 · 老板决策 + 小牛验证
- [README] 机器速览同步代理网关现状（`10.0.0.11` 实测 ping 不通，已下线）。 · 台账与规矩必须一致
- [流程] 新增 `scripts/sync-inventory.sh`，每日 cron 刷新台账，**仅在有变化时**提交推送（无变化静默退出，不产生空提交）。 · 落实铁律③「文档必须追上现实」，把人工刷新改为自动
- [INVENTORY-04] 新增定时任务台账（Hermes cron 3 个 + 系统 crontab 1 个），并约定「需要 LLM 生成/投递的报告走 Hermes cron，纯脚本走系统 crontab」。 · 定时任务此前无统一台账可查
- [台账生成] 容器状态归一化：去掉 `Up 10 days` 这类运行时长漂移，只保留状态与健康标记。 · 不归一化则每天必产生几十行假 diff，真实的容器增删会被淹没，cron 的「有变化才提交」形同虚设

## 2026-12-01 · 仓库建立（初版）

- [RULES-00] 建立总纲：价值排序（不弄坏 > 可回滚 > 可解释 > 快）、三级风险分级、管家权限边界。 · 此前规矩散落在会话记录与技能文件中，无法追溯与审计 · 老板决策
- [RULES-01] 固化目录与命名：部署在 `/vol1/1000/Docker/<项目>/`、源码在 `/vol1/1000/Workspace/GitHub/`、目录与容器名首字母大写、属主 `Jason:Users`。 · 历史多项目已按此执行，本次成文
- [RULES-02] 固化 Docker 部署规范：`./` 绑定挂载禁命名卷、统一 `fnos-network`、镜像锁 tag、新项目只建文件不启动、更新必须 `--force-recreate`；并入 9 条实测坑（compose `name` 与 project label 不一致、bind mount 变目录、`$` 插值、`.env:ro` 面板 500、`.env` 被重写丢注释、build 清空 SMB、端口变量不同步、`Created` vs `StartedAt`、健康检查 CWD 越界）。 · 均为真实踩坑
- [RULES-03] 固化端口与网络：对外非标端口、容器内端口不动、先查 `ss -tln` 与端口表、容器间走容器名、DNS 链路、CF 隧道纯 HTTP、HTTP 下 Secure Cookie 坑。 · 长期实践
- [RULES-04] 固化配置与凭据：配置优先写 `environment:`、`.env` 权限 600、凭据永不落库（含私有仓库）、只打键名与长度、老板不在聊天贴明文。 · 安全底线
- [RULES-05] 固化数据库与中间件约定：优先复用共享 PG/MariaDB/Redis/Mongo、compose 内连容器名、Redis 按库号隔离、数据库镜像锁小版本禁 `latest`（Mongo FCV 不可逆）。 · 血泪教训
- [RULES-06] 固化备份与恢复：删前必留药（tar 到 `/vol1/1000/Backup/`，SQLite 连 `-wal/-shm`）、删除后六项核验、备份必须演练、清理 Docker 空间按高危处理（禁 `system prune -a` 与 `volume prune`）。 · 防不可逆损失
- [RULES-07] 固化变更与审批：🟢/🟡/🔴 具体清单、请示模板（动作/影响/选项/回滚）、一次只改一件事、升级前必记旧 image ID。 · 风险控制
- [RULES-08] 固化排障铁律：五步顺序（看现状→查一手资料→查镜像内部→改配置优先→最后才重编译）、证据标准、禁止动作、容器在跑≠服务可用、结构性 diff、不把巧合写成因果、结论必须沉淀。 · 老板批评过「直接打补丁改镜像」
- [INVENTORY-01/02/03] 建立机器生成台账：容器 41 个（38 运行）、端口映射 34 项、PostgreSQL 27 库 / MariaDB 18 业务库。 · **台账禁止手写**，一律脚本从实机生成

### 同日完成的清理与新增（不涉规矩，记录备查）

- **新增项目 HiDNS**（`/vol1/1000/Docker/HiDNS`，端口 `18731`，镜像 `hidns:2.4.0-frozen`，SQLite 单文件）—— 文件与镜像就绪，**待老板手动启动**。上游 `HiPM-Tech/HiDNS` 与本机 `:8081` 的彩虹 dnsmgr（netcccyun，PHP）是**同名不同源的两个项目**，数据不可互迁；约定解析自动切换与证书仍留在彩虹版，HiDNS 只做域名资产/WHOIS/续费视角，避免双写同一批主记录。

- 删除 9 个陈旧 TradingAgents 系镜像 + `/vol1/1000/Docker/TradingAgents-AShare` 空壳目录，释放镜像空间 10.6 GB；数据备份留 `/vol1/1000/Backup/TradingAgents-AShare-20261130.tar.gz`。
- AiGoofishMonitor 启用 Bark 通道（`BARK_URL` 入 `.env`），并修复其面板「通知设置」保存 500（`.env` 只读挂载）；compose 顶层 `name` 对齐现网 project `ai-goofish-monitor`。
