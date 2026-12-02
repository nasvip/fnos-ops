# 台账 · 端口登记表

> 编号：`INVENTORY-02` · **分配新端口前必查本表 + `ss -tln`**，占用后登记于此
> 生成时间：2026-12-03 06:00

## 禁用段（不得直接对外暴露）

`80` `443` `3000` `3306` `5000` `5432` `6379` `8000` `8080` `27017` —— 常见端口，易撞车与被扫描。

## 业务端口分配（容器映射）

| 端口 | 容器 |
|---|---|
| 3018 | `TickFlow-Stock-Panel` |
| 3222 | `sun-panel` |
| 3306 | `mariadb` |
| 3332 | `gitea` |
| 3333 | `gitea` |
| 5700 | `qinglong` |
| 6379 | `redis2` |
| 6806 | `siyuan` |
| 6869 | `cookiecloud` |
| 8081 | `dnsmgr-web` |
| 8090 | `Halo` |
| 8091 | `SubWeb` |
| 8118 | `zashboard` |
| 8787 | `tavily-hikari` |
| 8888 | `proxy-checker` |
| 8889 | `mem0-api` |
| 8899 | `insprira` |
| 8931 | `ChanWorkstation` |
| 9000 | `RustFS` |
| 9588 | `trendradar` |
| 9589 | `trendradar-mcp` |
| 13080 | `DS-Bot` |
| 18080 | `mem0-dashboard` |
| 18721 | `AiGoofishMonitor` |
| 18777 | `AstrLink` |
| 23800 | `MagicResume` |
| 25500 | `Sub2Converter` |
| 27017 | `mongodb` |
| 27018 | `mongo-express` |
| 32112 | `sublinkpro` |
| 38888 | `hindsight` |
| 39999 | `hindsight` |
| 55432 | `postgres` |
| 59188 | `ydisks-xianyu-helper` |
| 64321 | `InfiniteCanvas` |

## 宿主自带服务（非容器）

| 端口 | 用途 |
|---|---|
| 443 / 5001 | fnOS Web 管理入口（HTTPS） |
| 22 | SSH |

## 预留段

| 段 | 用途 |
|---|---|
| 23700-23799 | Resin 代理动态监听预留 |

---

最后更新：2026-12-03（脚本生成）
