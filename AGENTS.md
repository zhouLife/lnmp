# AGENTS.md — zhouLife/lnmp 维护与升级指南

本文件供所有 AI 编程助手（Antigravity、Claude Code、Codex、Cursor 等）及仓库维护者在修改或升级本仓库时遵循。

---

## 1. 核心安全与架构原则（必须遵守）

1. **严禁引入或恢复 `vpser.net` / `lnmp.org` / `lnmp.com` / `vpszt.net` 下载镜像**（原站存在投毒风险）。所有软件包必须来自**官方上游源**或本仓库自托管的 **GitHub Releases 镜像**。
2. **双层下载机制**：
   - **第一层（优先加速）**：`lnmp.conf` 中的 `GitHub_Mirror='https://github.com/zhouLife/lnmp/releases/download/packages-latest'`（Fastly 全球 CDN，由 `.github/workflows/sync-packages.yml` 从官方源拉取并校验后发布）。
   - **第二层（自动容灾）**：`include/main.sh` 的 `Download_Files()` 会在 GitHub 镜像 10 秒超时或 404 时自动无缝回退官方源（带 `--connect-timeout=15 --timeout=30 --tries=3`）。
   - MySQL / MariaDB 大包自动跳过 `GitHub_Mirror`，直连官方 CDN（`cdn.mysql.com` / `downloads.mariadb.org` / USTC 镜像）。
3. **MySQL / MariaDB 默认选项保持不变**，除非用户明确要求修改数据库版本。
4. **以下组件不要随意升级版本**（避免破坏离线解压或旧版编译）：
   - `src/` 目录自带离线包：`jemalloc-5.3.0`、`gperftools-2.9.1`、`libunwind-1.2.1`、`libzip-1.3.2`、`icu4c-60_3`。
   - 仅用于老旧系统/PHP 5 的兼容库：`autoconf-2.13`、`pcre-8.45`、`openssl-1.0.2u`、`libmcrypt-2.5.8`、`mcrypt-2.6.8`、`mhash-0.9.9.9`。
   - `Openssl_New_Ver='openssl-1.1.1w'` 仍用于旧版 Nginx（< 1.25）及 Apache LAMP 的 `Install_Openssl_New()`，Nginx 1.25+ 请只升级 `Openssl_3_Ver`（OpenSSL 3.5 LTS 系列）。

---

## 2. 常规软件小版本升级流程（自动触发 Release 同步）

> **关键机制**：修改 `include/version.sh` 并推送到 `master` 分支后，**`.github/workflows/sync-packages.yml` 会自动运行**：
> 从官方源下载全部 31 个常用源码包 → 校验压缩包解压完整性 + 校验 `php.net/releases/active.php` 官方 SHA-256 → 生成 `SHA256SUMS.txt` → 自动覆盖更新 `packages-latest` Release。
> 也可以在 GitHub 仓库 `Actions -> Sync Official Packages to Release -> Run workflow` 手动触发。

### 2.1 升级 Nginx 稳定版
升级前先从 `https://nginx.org/en/download.html` 确认最新 **Stable version**，并校验 `https://nginx.org/download/nginx-X.Y.Z.tar.gz` 返回 HTTP 200。必须同步修改以下文件：
1. `include/version.sh`：`Nginx_Ver='nginx-X.Y.Z'`
2. `include/nginx.sh`：`Install_Nginx()` 入口处的硬编码拦截 `Nginx_Ver="nginx-X.Y.Z"` 与 `Nginx_Version="X.Y.Z"`（防止旧二进制 `version_compare` 覆盖）
3. `include/upgrade_nginx.sh`：交互提示中的示例版本号
4. `readme.md`：更新默认版本说明

### 2.2 升级 PHP 现有分支小版本（例如修复最新安全漏洞）
升级前先查询 `https://www.php.net/releases/active.php` 获取所有活跃分支的最新安全修复版，并校验对应 `.tar.bz2` 返回 HTTP 200：
1. `include/version.sh`：更新对应 `PHPSelect`（12–17）的 `Php_Ver='php-8.x.y'`
2. `include/main.sh`：同步更新顶部 `PHP_Info` 数组中的显示版本号（以及 `PHP_Selection()` 的默认选项，默认应指向当前成熟且处于安全维护期的无漏洞稳定版）
3. `readme.md`：同步更新版本号、安全漏洞说明及无人值守对照表

### 2.3 升级其他组件（OpenSSL / phpMyAdmin / Apache / Pure-FTPd / Redis / Memcached / APCu / ImageMagick / Imagick / Swoole / FreeType / Libiconv / Nghttp2 / NgxFancyIndex）
1. 修改 `include/version.sh` 中对应版本变量，**必须先 HEAD 校验官方下载链接返回 HTTP 200**，并检查 PECL 扩展的 PHP 最低/最高版本要求（如 `redis`、`swoole`、`memcached`、`apcu`、`imagick`）。
2. 如升级了 Apache 2.4，同步更新 `include/main.sh` 中的 `Apache_Info`。
3. 如升级了 phpMyAdmin，同步更新 `include/upgrade_phpmyadmin.sh` 提示示例。
4. 同步更新 `readme.md`。

---

## 3. 新增 PHP 新大版本（例如未来新增 PHP 8.7）完整检查清单

除了修改版本号，还必须检查并同步以下全部位置：
1. **确认官方 `./configure` 变更**：拉取 `php/php-src` 对应 tag 的 `ext/*/config.m4`，确认是否有移除/内置的编译参数（例如 PHP 8.4 移除内置 `imap`，PHP 8.5 起 OPcache 内置、移除 `--enable-opcache` 且不能写 `zend_extension="opcache.so"`；PHP 8.1+ 原生支持 OpenSSL 3，**不要**调用 `PHP_Openssl3_Patch`）。
2. `include/version.sh`：新增 `PHPSelect="18"` 分支。
3. `include/main.sh`：更新 `PHP_Info`、`PHP_Selection()`、`Download_Files()` 正则、`Check_CMPT()` 正则。
4. `install.sh`：在 `Install_PHP()` 中新增 `Install_PHP_87`。
5. `include/php.sh`：新增 `Install_PHP_87()`，更新 `PHP_with_Sodium()` 和 `PHP_with_Imap()` 的序号范围正则。
6. `include/upgrade_php.sh`：新增 `Upgrade_PHP_87()`，更新 `Start_Upgrade_PHP()` 和 `Upgrade_PHP()` 的版本匹配正则。
7. `include/apache.sh` & `include/end.sh`：更新 `PHPSelect` 范围正则（确保 LNMPA/LAMP 正常检测 `libphp.so`）。
8. 多 PHP 共存与扩展支持：
   - 新增 `conf/enable-php8.7.conf`
   - 更新 `include/multiplephp.sh`、`include/upgrade_mphp.sh`、`conf/lnmp`、`addons.sh`
   - 检查 `include/opcache.sh`、`include/php_swoole.sh`、`include/redis.sh` 的版本范围正则
9. `.github/workflows/sync-packages.yml`：将新序号加入 `for sel in 13 14 15 16 17 ...` 循环，使其自动同步进 `packages-latest` Release。
10. `readme.md`：更新版本一览与无人值守对照表。

---

## 4. 提交前必做校验

1. 对所有修改过的 Shell 脚本执行 `bash -n <file>`，确保 0 语法错误。
2. 确认所有新增/修改的官方下载 URL 均可访问（HTTP 200）。
3. 推送 `master` 后（若修改了 `include/version.sh` 或 `.github/workflows/sync-packages.yml`），检查 GitHub Actions `Sync Official Packages to Release` 是否成功（绿勾）并已更新 `packages-latest` Release 资产。
