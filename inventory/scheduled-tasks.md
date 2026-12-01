# 台账 · 定时任务

> 编号：`INVENTORY-04` · 由脚本从 Hermes cron 与系统 crontab 采集
> 生成时间：2026-12-01 12:34

## Hermes cron（agent 任务，带投递）

| 任务 | 计划 | 说明 |
|---|---|---|
| fnOS 晨间简报 | `30 8 * * *` | 系统/容器/存储/巡检摘要 → 飞书 |
| fnOS 晚间总结 | `30 20 * * *` | 当日运行总结 → 飞书 |
| GitHub 源码上游巡检 | `0 4 * * *` | fetch 对比上游，汇入晨报 |

## 系统 crontab（纯脚本，不经 LLM）

| 计划 | 命令 | 说明 |
|---|---|---|
| `*/30 * * * *` | `/usr/sbin/logrotate /etc/logrotate.d/rsyslog > /dev/null 2>&1` | 系统日志轮转（fnOS 自带） |
| `0 6 * * *` | `/bin/bash /root/fnos-ops/scripts/sync-inventory.sh >> /root/fnos-ops/logs/cron.l` | 台账自动同步：刷新 inventory/，有变化才提交推送 |

## 约定

- 需要 **LLM 生成内容 / 投递报告** 的任务放 Hermes cron；纯脚本任务放系统 crontab（零 LLM 成本、不依赖会话）。
- 新增或改动定时任务后，重跑本文件生成逻辑并提交（保持台账与现实一致）。

---

最后更新：2026-12-01
