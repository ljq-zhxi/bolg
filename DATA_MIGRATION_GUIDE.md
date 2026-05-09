# Bolg 数据迁移方案

本文档说明如何把当前 Docker/H2 数据迁移到 MySQL。推荐使用应用自带的完整备份与恢复能力迁移，不建议直接复制 H2 数据库文件或手写 SQL 转换。

## 迁移原则

- 源环境先完整备份，确认备份包可下载后再启动目标 MySQL 环境。
- H2 的数据库文件不能直接给 MySQL 使用，`/root/.bolg/db/*.mv.db` 只适用于 H2。
- MySQL 目标环境使用独立 Docker volume，避免覆盖或污染 H2 源数据。
- 迁移完成并完成校验前，不要执行 `docker-compose down -v` 删除 H2 源数据卷。

## 数据范围

完整备份包含：

- 文章、页面、分类、标签、评论、菜单、用户、角色、系统配置等数据库数据
- 工作目录内的附件、主题、插件、密钥、插件配置等文件数据

完整备份通常不包含：

- H2 原始数据库目录 `db`
- 搜索索引目录 `indices`
- 旧备份目录 `backups`
- 运行日志

## 推荐迁移流程

### 1. 启动并确认 H2 源环境正常

```bash
cd /Users/jianqiu.lei/PycharmProjects/0507/bolg
docker-compose up -d --no-build
curl -s http://127.0.0.1:8090/actuator/health
```

健康检查返回 `UP` 后，访问控制台：

```text
http://127.0.0.1:8090/console
```

### 2. 在控制台创建完整备份

进入控制台后，打开备份页面，创建一次完整备份并等待状态变为成功。

备份成功后建议直接在页面下载备份包到本机。备份文件也会保存在容器工作目录：

```text
/root/.bolg/backups
```

也可以通过命令查看并复制备份包：

```bash
docker exec bolg ls -lh /root/.bolg/backups
mkdir -p backups
docker cp bolg:/root/.bolg/backups/<backup-file>.zip ./backups/
```

将 `<backup-file>.zip` 替换为实际备份文件名。

### 3. 停止 H2 源环境

```bash
docker-compose down
```

不要加 `-v`。普通 `down` 只停止容器，不会删除 H2 数据卷。

### 4. 启动 MySQL 目标环境

如果本地已经构建过镜像：

```bash
docker-compose -f docker-compose.mysql.yml up -d --no-build
```

如果还没有构建镜像：

```bash
docker-compose -f docker-compose.mysql.yml up --build -d
```

MySQL 版会使用两个独立数据卷：

```text
bolg_bolg_mysql_workdir   # Bolg 工作目录
bolg_bolg_mysql_data      # MySQL 数据目录
```

确认服务状态：

```bash
docker-compose -f docker-compose.mysql.yml ps
curl -s http://127.0.0.1:8090/actuator/health
```

### 5. 恢复备份包

访问 MySQL 目标环境：

```text
http://127.0.0.1:8090/console
```

在全新的 MySQL 环境中完成必要的首次访问流程，然后进入控制台备份/恢复页面，上传第 2 步下载的完整备份包并执行恢复。

恢复完成后重启 MySQL 版服务：

```bash
docker-compose -f docker-compose.mysql.yml restart bolg
```

## 校验清单

迁移后建议逐项检查：

- 后台控制台可以正常登录
- 文章、页面、分类、标签、评论数量正确
- 用户、角色、权限可用
- 附件图片可以正常访问
- 主题、插件、插件配置正常
- 首页、文章详情页、控制台、用户中心可访问
- 健康检查返回 `UP`

常用命令：

```bash
curl -s http://127.0.0.1:8090/actuator/health
docker-compose -f docker-compose.mysql.yml logs -f bolg
docker exec -it bolg-mysql mysql -uroot -pbolg bolg
```

进入 MySQL 后可以查看核心数据：

```sql
SHOW TABLES;
SELECT COUNT(*) FROM extensions;
SELECT name, version FROM databasechangelog ORDER BY orderexecuted DESC LIMIT 10;
```

## 回滚方案

如果 MySQL 迁移后发现问题，先停止 MySQL 环境：

```bash
docker-compose -f docker-compose.mysql.yml down
```

然后启动原 H2 环境：

```bash
docker-compose up -d --no-build
```

只要没有执行过 `docker-compose down -v` 删除 H2 源数据卷，原 H2 数据仍然保留。

## 重新迁移

如果 MySQL 目标环境需要清空后重新恢复，可以删除 MySQL 版数据卷：

```bash
docker-compose -f docker-compose.mysql.yml down -v
docker-compose -f docker-compose.mysql.yml up -d --no-build
```

注意：这只会删除 MySQL 目标环境的 `bolg_bolg_mysql_workdir` 和 `bolg_bolg_mysql_data`，不会删除默认 H2 环境的 `bolg_bolg_data`。

## 不推荐的迁移方式

不要直接复制下面的文件到 MySQL 环境：

```text
/root/.bolg/db/*.mv.db
```

也不建议从 H2 导出 SQL 后直接导入 MySQL。H2 和 MySQL 的 SQL 方言、字段类型、索引、初始化变更记录存在差异，直接 SQL 迁移容易造成启动失败或数据不一致。
