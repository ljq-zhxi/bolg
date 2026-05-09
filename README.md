# Bolg

Bolg 是一个面向内容创作和站点管理的开源建站项目，包含文章、页面、分类、标签、评论、附件、主题、插件、用户、权限、通知、备份恢复和控制台等完整功能。

## 快速开始

本项目使用 Gradle 构建后端，使用 pnpm 构建前端。

```bash
./gradlew clean build
```

默认服务端口为 `8090`，控制台入口为 `/console`，用户中心入口为 `/uc`。

启动指引：

- 本地启动：见 [LOCAL_START_GUIDE.md](./LOCAL_START_GUIDE.md)
- Docker 启动：见 [DOCKER_START_GUIDE.md](./DOCKER_START_GUIDE.md)
- 数据迁移：见 [DATA_MIGRATION_GUIDE.md](./DATA_MIGRATION_GUIDE.md)

## 主要功能

- 内容管理：文章、独立页面、分类、标签、评论、回收站和内容编辑器。
- 站点能力：主题、菜单、附件、搜索、缓存、SEO 相关扩展点。
- 系统管理：用户、角色、权限、登录认证、个人访问令牌、通知、备份和恢复。
- 扩展能力：插件体系、扩展点、开放 API 和多语言控制台。

## 许可证

本项目遵循 GPL-v3.0 协议。
