# 台账 · 数据服务

> 编号：`INVENTORY-03` · **密码不落库**，一律查对应容器 env 或项目 `.env`
> 生成时间：2026-12-01 12:24

## 实例一览

| 服务 | 宿主地址 | 容器内地址 | 容器名 | 版本 |
|---|---|---|---|---|
| PostgreSQL | `10.0.0.8:55432` | `postgres-db:5432` | `postgres` | 见 `docker exec postgres postgres --version` |
| MariaDB | `10.0.0.8:3306` | `mariadb:3306` | `mariadb` | — |
| Redis | `10.0.0.8:6379` | `redis2:6379` | `redis2` | 8.12 |
| MongoDB | `10.0.0.8:27017` | `mongodb:27017` | `mongodb` | 8.2.12 |

## PostgreSQL 库（27 个）

```
1flowbase
Jason
amcfy-music
clawith
gankaigc
gemini-business2api
gitea
gptGrok2api
halo
hermes-hindsight
hindsight
hyperms
ikik_api
mem0
mtphotos
n8n
new-api
novanova_studio
postgres
safeline-ce
stock-data
stock-t-a
stock-web
stocl-new-data
temporal
temporal_visibility
ydisks_xianyu
```

## MariaDB 库（18 个，已排除系统库）

```
Bettafish
InStock
dnsmgr-mysql
fusion
gemini-balance
gitea
gpt-load
halo
instockdb
mydatabase
new-api
nocobase
stock-new-db
stock-new-fastapi
waoowaoo
xianyu-auto-reply
xiaozhi-esp32-server-db
yudao
```

## 约定

- 新项目**优先复用**上述实例，不新起数据库容器。
- compose 内连**容器名**，不写宿主 IP。
- Redis 按**库号**隔离业务（不同项目用不同 db）。
- 数据库镜像**锁小版本**，禁 `latest`（见 `RULES-05`）。

---

最后更新：2026-12-01（脚本生成）
