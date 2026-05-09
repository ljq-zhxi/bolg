# Bolg 本地启动指引

本文档说明不使用 Docker 时，如何在本机直接启动 Bolg 项目。

## 环境要求

本地启动需要本机安装：

- JDK 21
- Node.js，推荐 22.x
- pnpm 10.30.3

检查命令：

```bash
java -version
node -v
pnpm -v
```

如果没有 pnpm，可以使用 Corepack：

```bash
corepack enable
corepack prepare pnpm@10.30.3 --activate
```

也可以用 npm 安装：

```bash
npm install -g pnpm@10.30.3
```

## 一键本地启动

进入项目目录：

```bash
cd /Users/jianqiu.lei/PycharmProjects/0507/bolg
```

启动应用：

```bash
./gradlew :application:bootRun
```

首次启动会自动构建前端并启动后端，时间会比较久。启动成功后访问：

```text
http://127.0.0.1:8090
http://127.0.0.1:8090/console
http://127.0.0.1:8090/uc
```

默认使用 H2 文件数据库，数据目录为：

```text
~/.bolg
```

数据库文件位于：

```text
~/.bolg/db/bolg.mv.db
```

日志文件位于：

```text
~/.bolg/logs/bolg.log
```

## 指定本地数据目录

如果不想使用默认的 `~/.bolg`，可以指定工作目录：

```bash
./gradlew :application:bootRun --args='--halo.work-dir=/Users/jianqiu.lei/PycharmProjects/0507/bolg/.local-data'
```

这种方式适合开发调试，数据会保存在项目下的 `.local-data` 目录。

## 使用本机 MySQL 启动

先准备 MySQL 数据库：

```sql
CREATE DATABASE bolg DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci;
```

然后启动应用：

```bash
./gradlew :application:bootRun --args='--spring.r2dbc.url=r2dbc:pool:mysql://127.0.0.1:3306/bolg --spring.r2dbc.username=root --spring.r2dbc.password=bolg --spring.sql.init.platform=mysql --halo.work-dir=/Users/jianqiu.lei/PycharmProjects/0507/bolg/.local-mysql-data'
```

请把 `root`、`bolg` 替换成本机 MySQL 的实际用户名和密码。

## 先构建再运行 Jar

也可以先构建可运行 Jar：

```bash
./gradlew :application:bootJar -x test
```

运行：

```bash
java -jar application/build/libs/halo-*.jar
```

如果要指定数据目录：

```bash
java -jar application/build/libs/halo-*.jar --halo.work-dir=/Users/jianqiu.lei/PycharmProjects/0507/bolg/.local-data
```

## 前端开发

如果只是本地运行完整应用，不需要单独启动前端，`./gradlew :application:bootRun` 会自动构建控制台和用户中心资源。

如果需要开发前端页面，可以单独安装前端依赖并启动 Vite：

```bash
cd /Users/jianqiu.lei/PycharmProjects/0507/bolg/ui
pnpm install
pnpm dev
```

前端开发服务默认端口为：

```text
http://127.0.0.1:3000
```

后端仍然使用：

```text
http://127.0.0.1:8090
```

## 常见问题

### 本地启动需要 Java 21 吗？

需要。Docker 启动不要求本机 Java 21，但本地直接执行 Gradle 或 Jar 时需要 JDK 21。

### 报错 command npm 或 command pnpm

说明本机没有安装 Node.js、npm 或 pnpm，或者命令不在 `PATH` 中。先确认：

```bash
node -v
npm -v
pnpm -v
```

### 端口 8090 被占用

可以换端口启动：

```bash
./gradlew :application:bootRun --args='--server.port=8091'
```

访问地址改为：

```text
http://127.0.0.1:8091
```

### 清空本地 H2 数据

默认数据目录是 `~/.bolg`。确认不需要保留数据后再删除：

```bash
rm -rf ~/.bolg
```

如果启动时指定了 `--halo.work-dir`，则删除对应目录。
