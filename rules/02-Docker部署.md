# RULES-02 · Docker 部署

> 编号：`RULES-02` · 管什么：compose 怎么写、容器怎么起、更新怎么更

## 1. 标准 compose 骨架

```yaml
name: <项目名>                      # 必须与现网 project label 一致，见 §4.1

services:
  app:
    image: <repo>:<固定tag>          # 禁 :latest（数据库镜像绝对禁止）
    container_name: <首字母大写的项目名>
    restart: unless-stopped
    init: true                      # 有 tini/dumb-init 传统需求时加
    ports:
      - "18721:8000"                # 宿主非标端口 : 容器内端口（容器内不动）
    volumes:
      - ./data:/app/data            # 一律 ./ 绑定挂载，禁命名卷
    environment:
      TZ: Asia/Shanghai
      # 配置直接写这里，不建 .env（除非项目强依赖）
    networks:
      - fnos-network
    logging:
      driver: json-file
      options:
        max-size: "10m"
        max-file: "3"

networks:
  fnos-network:
    external: true
```

**四条不含糊**：
1. **卷**：全部 `./xxx:/path` 绑定挂载，**严禁命名卷**（老板 2026-08-14 明确）。
2. **网络**：全部接入 `fnos-network`（顶层声明 `external: true`）；service 内只写 `networks: [fnos-network]`，不要在 service 级写 `name/external`。
3. **镜像**：语义版本 tag 或 digest；只有 `latest` 的预构建镜像，拉下来后 `docker tag` 冻结成本地 tag（如 `ai-goofish:2.5-frozen`）并去掉 `pull_policy: always`。
4. **数据库镜像锁小版本**（如 `mongo:8.2`、`postgres:16.4`），禁 `latest` —— 大版本跃迁会触发存储格式不兼容（FCV），回滚极痛。

## 2. 启动纪律

- **新项目默认「只建文件、不启动」**：目录 + compose + `.env` + 支持文件就绪，`docker compose config -q` 校验通过后汇报，**等老板明确说启动**。
- 启动命令在 Hermes 的 foreground 模式会被安全守卫拦截，需 `background=true` 执行后等待。
- 启动完必做三件事：`docker ps` 看状态、`docker logs --tail 30` 看启动日志、宿主 `curl` 探活返回 200。

## 3. 更新纪律

```bash
# 1) 拉新镜像（或重新 tag 覆盖同名本地 tag）
# 2) 重建 —— 同名 tag 覆盖后 compose 不会自动重建
docker compose up -d --force-recreate
# 3) 验证真的生效：容器 Image ID 必须等于新镜像 ID
docker inspect <容器> --format '{{.Image}}'
docker images --format '{{.ID}} {{.Repository}}:{{.Tag}}' | grep <repo>
```

**只看 `docker ps` 显示 `Up` 不算更新成功** —— 同名 tag 被覆盖后，旧容器仍指向旧 image ID。

## 4. 坑清单（全部实测踩过，按此避免）

### 4.1 compose 顶层 `name:` 必须与现网 project label 一致
否则 `docker compose up -d` 把容器当新 project 去建，报 `Conflict. The container name is already in use`。
核对：`docker inspect <容器> --format '{{index .Config.Labels "com.docker.compose.project"}}'`
修法：改 `name:` 与 label 一致，或 `docker compose -p <现网project> up -d`。

### 4.2 bind mount 宿主不存在的文件会变成目录
写 `- ./app.log:/app/app.log` 但宿主没有该文件 → Docker 建成同名**目录**，应用写文件报 `IsADirectoryError`（实测 proxy-checker）。
修法：先 `touch` 预置文件，或改用已挂载目录内的路径。

### 4.3 fnOS compose 的 `$` 插值异常
- `$$` 转义**不生效**；`env_file` 里的值也会被 `$` 吃掉。
- **含 `$` 的值（PHC 哈希、带 `$` 的密码）传不进 compose**。
修法：改用不含 `$` 的值；必须含 `$` 时走 `docker run --env-file`（实测原样传递）。

### 4.4 `.env` 只读挂载会让应用面板保存 500
应用若需要写 `.env`（如 AiGoofishMonitor 的通知设置），`- ./.env:/app/.env:ro` 会导致保存接口 500。
修法：去掉 `:ro` 重建。**但先读 §4.5**。

### 4.5 有些应用保存配置时会把 `.env` 整文件重写
`dotenv_values` 读键值后覆写 → 手写注释全丢（实测 54 行 17 条注释 → 30 行 0 条）。
修法：改前 `cp -a .env .env.<stamp>`；验证完可用备份回填（键集合一致则功能不变）。

### 4.6 本地 `docker build` 会误清 SMB 共享
BuildKit 临时挂载卸载会被 fnOS 的 resmon 误判为整卷卸载，**清空全部 Samba 共享**。
修法：构建时加 `TMPDIR=/tmp` 隔离；构建前后核对 SMB 共享配置；已清空则去 WebUI 翻转一次 SMB 开关恢复。**严禁在 `smb.custom.conf` 里静态写死共享目录。**

### 4.7 `ports:` 与 env 里的端口变量必须同步
改了 `*_PORT` 变量却不动 `ports:` 后半段 → 映射指向没人监听的端口，表现为宿主 `curl` 返回 `000` 而容器内正常，**日志和健康检查都不报错**。

### 4.8 容器是否跑了新配置，看 `Created` 不看 `StartedAt`
`docker restart` **不重读** compose 与 env_file，必须 `up -d --force-recreate`。

### 4.9 健康检查 CWD 越界
`OCI runtime exec failed: current working directory is outside of container mount namespace root` 是重启初期的正常现象，等几轮自动恢复，别误判为故障。

---

最后更新：2026-12-01 · 变更请同步 `CHANGELOG.md`
