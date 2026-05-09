# Bolg Docker 启动指引

本文档说明如何使用 Docker 一键启动 Bolg 项目。

## 环境要求

本机不需要安装 Java 21。项目会在 Docker 镜像内部使用 JDK 21 完成构建和运行。

你只需要准备：

- Docker
- Docker Compose
- 可访问外网的网络环境，用于首次构建时下载 Gradle、Node、pnpm 和项目依赖

Windows 推荐使用 Docker Desktop，并启用 WSL2 backend。macOS 也可以使用 OrbStack。

## macOS / Linux 启动

进入项目目录：

```bash
cd /Users/jianqiu.lei/PycharmProjects/0507/bolg
```

启动：

```bash
docker-compose up --build -d
```

如果你的 Docker 支持新版 Compose，也可以使用：

```bash
docker compose up --build -d
```

## 使用 MySQL 启动

默认的 `docker-compose.yml` 使用内置 H2 文件数据库。如果希望使用 MySQL，可以使用 `docker-compose.mysql.yml`：

```bash
docker-compose -f docker-compose.mysql.yml up --build -d
```

如果已经构建过 `bolg:local` 镜像，也可以跳过构建：

```bash
docker-compose -f docker-compose.mysql.yml up -d --no-build
```

MySQL 连接信息：

```text
Host: localhost
Port: 3306 inside Docker network only
Database: bolg
Username: root
Password: bolg
```

应用连接 MySQL 使用的是容器网络地址：

```text
r2dbc:pool:mysql://mysql:3306/bolg
```

MySQL 数据保存在 Docker volume：

```text
bolg_bolg_mysql_workdir
bolg_bolg_mysql_data
```

如果需要从默认 H2 数据迁移到 MySQL，请查看 [DATA_MIGRATION_GUIDE.md](./DATA_MIGRATION_GUIDE.md)。

查看 MySQL 数据：

```bash
docker exec -it bolg-mysql mysql -uroot -pbolg bolg
```

进入 MySQL 后可以执行：

```sql
SHOW TABLES;
SELECT * FROM extensions LIMIT 10;
```

停止 MySQL 版服务：

```bash
docker-compose -f docker-compose.mysql.yml down
```

停止并删除 MySQL 数据：

```bash
docker-compose -f docker-compose.mysql.yml down -v
```

## Windows 启动

在 PowerShell 中进入项目目录，例如：

```powershell
cd C:\path\to\bolg
```

启动：

```powershell
docker-compose up --build -d
```

如果你的 Docker Desktop 支持新版 Compose，也可以使用：

```powershell
docker compose up --build -d
```

## 访问地址

启动完成后访问：

```text
http://localhost:8090
```

后台控制台：

```text
http://localhost:8090/console
```

用户中心：

```text
http://localhost:8090/uc
```

首次访问会进入初始化流程，请按页面提示创建站点和管理员账号。

## 常用命令

查看日志：

```bash
docker-compose logs -f bolg
```

停止服务：

```bash
docker-compose down
```

停止服务并删除数据卷：

```bash
docker-compose down -v
```

重新构建并启动：

```bash
docker-compose up --build -d
```

## 数据持久化

项目数据保存在 Docker volume：

```text
bolg_bolg_data
```

容器内工作目录为：

```text
/root/.bolg
```

正常执行 `docker-compose down` 不会删除数据。只有执行 `docker-compose down -v` 才会删除数据卷。

## 常见问题

### 本机没有 Java 21 可以启动吗？

可以。Docker 启动不依赖本机 Java，JDK 21 已在 Dockerfile 中声明：

```dockerfile
FROM eclipse-temurin:21-jdk AS source-build
```

只有直接在本机执行 `./gradlew` 时，才需要本机安装 JDK 21。

### 首次启动很慢怎么办？

首次构建会下载 Gradle、前端依赖和后端依赖，耗时较长是正常现象。请保持网络可用并等待构建完成。

### 报错：compose build requires buildx 0.17 or later

这是 Docker Compose 需要的 Buildx 版本过低导致的。

推荐处理方式：升级 Docker Desktop 或 OrbStack 到较新版本，然后重新执行：

```bash
docker-compose up --build -d
```

如果使用 OrbStack，可以先检查当前版本：

```bash
docker buildx version
docker-compose version
docker context show
```

当 `docker context show` 输出为 `orbstack`，但 `docker buildx version` 低于 `v0.17.0` 时，说明是本机 Docker CLI / Buildx 插件版本偏旧。可以通过 OrbStack 菜单检查更新，或更新本机 Docker CLI / Buildx 插件。

macOS Homebrew 用户可尝试：

```bash
brew update
brew upgrade docker docker-compose docker-buildx
docker buildx version
```

如果暂时不能升级 Docker，可以先用传统 `docker build` 构建镜像，再让 Compose 直接启动已构建好的镜像。

macOS / Linux：

```bash
DOCKER_BUILDKIT=0 docker build -t bolg:local .
docker-compose up -d --no-build
```

Windows PowerShell：

```powershell
$env:DOCKER_BUILDKIT=0
docker build -t bolg:local .
docker-compose up -d --no-build
```

如果使用新版 Compose 命令，则把 `docker-compose` 替换为 `docker compose`。

### 端口 8090 被占用怎么办？

修改 `docker-compose.yml` 中的端口映射，例如：

```yaml
ports:
  - "8091:8090"
```

然后重新启动：

```bash
docker-compose up --build -d
```

访问地址改为：

```text
http://localhost:8091
```

### 访问 /console 报错：ui/console.html does not exist

如果日志里看到类似错误：

```text
java.io.FileNotFoundException: class path resource [ui/console.html] cannot be opened because it does not exist
```

说明当前镜像里的后端 jar 没有包含前端构建产物。请重新构建镜像并启动：

```bash
docker-compose down
docker-compose up --build -d
```

如果你的环境仍然受 Buildx 版本限制，可以使用：

```bash
DOCKER_BUILDKIT=0 docker build --no-cache -t bolg:local .
docker-compose up -d --no-build
```

### 构建时报错：A problem occurred starting process 'command npm' 或 'command pnpm'

如果看到类似错误：

```text
Execution failed for task ':ui:pnpmSetup'
A problem occurred starting process 'command npm'
```

或：

```text
Execution failed for task ':ui:pnpmInstall'
A problem occurred starting process 'command pnpm'
```

说明当前构建镜像里缺少 Node/npm/pnpm，前端依赖无法安装，构建失败。请确认 Dockerfile 的 `source-build` 阶段包含 Node/npm/pnpm 安装步骤，然后重新无缓存构建：

```bash
docker-compose down
DOCKER_BUILDKIT=0 docker build --no-cache -t bolg:local .
docker-compose up -d --no-build
```
