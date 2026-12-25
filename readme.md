# LNMP 一键安装包（自维护安全版）

一个用 Linux Shell 编写的 LNMP（Nginx / MySQL / PHP）、LNMPA、LAMP 一键编译安装脚本，支持 Debian、Ubuntu、Rocky Linux、AlmaLinux、CentOS、RHEL、Fedora、Oracle Linux、Amazon Linux、Alibaba Cloud Linux、openEuler、Anolis OS 等主流 Linux 发行版。

---

## 1. VPS 安装步骤

> **环境要求**：使用 **root** 用户执行；推荐使用 Debian 11/12/13、Ubuntu 22.04/24.04、Rocky/AlmaLinux 8/9 等主流系统。
> - **512MB 内存 VPS**：建议保持 `lnmp.conf` 默认 `Enable_Swap='y'`，数据库选 `2`（MySQL 5.5，默认二进制包秒装，空载仅约 50MB）或 `0`（不装数据库）；**切勿选 MySQL 8.0 / 8.4**。
> - **1GB 内存 VPS**：推荐 MySQL 5.5 / 5.7 或 MariaDB 10.6。
> - **2GB+ 内存或 ARM64（AWS Graviton）VPS**：推荐 MySQL 8.0 / 8.4 LTS（原生支持 x86_64 与 ARM64 二进制包）。

### 第 1 步：安装 `git` 与 `screen`

* **Debian / Ubuntu**：
```bash
apt-get update && apt-get install -y git screen
```
* **CentOS / Rocky / AlmaLinux / RHEL / Fedora**：
```bash
yum install -y git screen
```

### 第 2 步：创建 `screen` 会话（防止编译中途 SSH 断线）

```bash
screen -S lnmp
```
> 如中途 SSH 断线，重新登录后执行 `screen -r lnmp` 即可回到安装界面。在 `screen` 内想向上翻看日志请按 `Ctrl+A` 再按 `[`（按 `Esc` 或 `q` 退出），不要直接滚鼠标滚轮。

### 第 3 步：克隆本仓库并进入目录

```bash
git clone https://github.com/zhouLife/lnmp.git && cd lnmp
```
* **可选配置**：如需修改默认网站/数据库目录、添加编译参数、关闭 GitHub Releases 加速源（`GitHub_Mirror=''`）或在中国大陆 VPS 将 MariaDB 切至 USTC 镜像（`country='CN'`），可在安装前编辑 `lnmp.conf`：
```bash
vim lnmp.conf
```

### 第 4 步：执行一键安装

#### 方式 A：交互式安装（推荐）
```bash
./install.sh lnmp
```
> 如需 LNMPA 或 LAMP 架构，将 `lnmp` 替换为 `lnmpa` 或 `lamp` 即可。

按提示依次选择：
1. **数据库版本**：直接回车默认安装 `2: MySQL 5.5.62`（x86_64 下已默认走官方二进制包 10 秒解压安装），或按内存情况选择 MySQL 5.7 / 8.0 / 8.4、MariaDB 10.6 / 10.11，输入 `0` 为不安装数据库。
2. **MySQL root 密码**：输入你的数据库 root 密码（留空会随机生成）。
3. **InnoDB 引擎**：直接回车默认启用（`Y`）。
4. **PHP 版本**：直接回车默认安装 **`15: PHP 8.4.29`**（最新安全修复版），也可选择 `14`（PHP 8.3.38）、`16`（PHP 8.5.14）或 `17`（PHP 8.6.1）。
5. **内存分配器**：直接回车默认 `1`（不安装），或按需选 `2`（Jemalloc）。
6. 确认配置后按任意键开始自动安装。

#### 方式 B：无人值守一键安装

* **x86_64 通用（Nginx 1.30.9 + MySQL 5.5 二进制包 + PHP 8.4.29）**：
```bash
LNMP_Auto="y" DBSelect="2" Bin="y" DB_Root_Password="请修改为你的强密码" InstallInnodb="y" PHPSelect="15" SelectMalloc="1" ./install.sh lnmp
```
* **2GB+ 内存 / ARM64（AWS Graviton）推荐（Nginx 1.30.9 + MySQL 8.0 二进制包 + PHP 8.4.29）**：
```bash
LNMP_Auto="y" DBSelect="5" Bin="y" DB_Root_Password="请修改为你的强密码" InstallInnodb="y" PHPSelect="15" SelectMalloc="1" ./install.sh lnmp
```

### 第 5 步：验证安装与建站

安装完成后终端会显示 `Install lnmp V2.1 completed! enjoy it.`，可执行以下命令核验：
```bash
nginx -v        # 预期显示 nginx/1.30.9
php -v          # 预期显示 PHP 8.4.29（或你选择的 8.3/8.5/8.6）
lnmp status     # 查看 Nginx / PHP-FPM / MySQL 运行状态
```

常用建站与扩展命令：
```bash
lnmp vhost add                 # 添加网站虚拟主机（可一键签发免费 SSL）
./addons.sh install redis      # 安装 Redis 8.12.2 + PHPRedis 6.4.0
./addons.sh install opcache    # 配置 OPcache（PHP 8.5+ 已内置，自动生成优化配置）
./install.sh mphp              # 按需再安装其他 PHP 版本共存（支持至 PHP 8.6）
```

> 若编译出错，请查看 `/root/lnmp-install.log` 定位原因。

---

## 2. 本仓库核心特性与内置版本（2026-12）

### 与原版的主要区别
* **彻底移除第三方未知镜像**：已清除所有存在供应链风险的旧第三方镜像域名，绝不从非官方站点拉取源码包。
* **双层自动下载与全球容灾**：
  1. **第一层（优先加速）**：内置 GitHub Actions 工作流（`.github/workflows/sync-packages.yml`），自动从各软件官网拉取 31 个常用核心与扩展源码包，完成解压完整性校验与 `php.net` 官方 SHA-256 核验后，发布至本仓库的 [`packages-latest` Release](https://github.com/zhouLife/lnmp/releases/tag/packages-latest)（Fastly 全球 CDN，亚太/欧美高速直连）。
  2. **第二层（自动回退）**：若遇到未收录的历史版本、MySQL 大包或个别网络无法访问 GitHub，脚本在 10 秒超时后自动无缝回退到官方上游多源（带 15 秒连接超时与 3 次重试），无需人工干预。
  3. 如需关闭 GitHub 加速源直连官网，在 `lnmp.conf` 中设置 `GitHub_Mirror=''` 即可；中国大陆 VPS 可将 `country='US'` 改为 `country='CN'`，MariaDB 将使用 USTC 镜像。
* **MySQL 5.5 默认二进制包秒装**：保持数据库版本列表不变，并修复原版直接回车走 MySQL 5.5 源码编译的耗时问题，x86_64 架构下默认采用官方二进制包解压安装，大幅缩短 512MB / 1GB 小内存 VPS 安装时间。
* **PHP 8.4+ / 8.5+ / 8.6 全面适配**：
  * PHP 8.4 起官方移除了内置 `imap` 扩展，脚本已自动跳过 `--with-imap` 避免编译失败；
  * PHP 8.5 / 8.6 起 OPcache 已内置到核心，编译脚本与 `./addons.sh install opcache` 已同步适配，不再传入已废弃的 `--enable-opcache` 参数和 `zend_extension="opcache.so"`；
  * 完整适配多 PHP 共存（`./install.sh mphp`）、升级（`./upgrade.sh php` / `./upgrade.sh mphp`）、虚拟主机选择（`lnmp vhost add`）与扩展安装（`./addons.sh`）。
* **闭源加密组件说明**：由于已彻底移除第三方镜像，SourceGuardian、ionCube、ZendGuardLoader 及 Nginx Lua 模块不再在线自动下载；如有需要请直接前往对应官方站点手动下载安装。

### 默认内置软件版本一览
* **Nginx（最新稳定版）**：`nginx-1.30.9`，默认搭配 **OpenSSL `3.5.10` LTS**（原生支持 HTTP/2 与 HTTP/3 QUIC 0-RTT），`ngx-fancyindex` 升级至 `0.6.0`。
* **PHP（2026-12-17 官方安全修复版）**：已修复 2026 年下半年披露的多项高危/严重安全漏洞（含 `CVE-2026-151113`、`CVE-2026-150630`、`CVE-2026-150691`、`CVE-2026-151070`、`CVE-2026-128988` 等）：
  * 序号 `13`：`PHP 8.2.37`（含 2026-12-17 安全补丁；8.2 分支将于 2026-12-31 停止官方安全维护，建议迁移至 8.3+）
  * 序号 `14`：`PHP 8.3.38`（安全维护中，推荐）
  * 序号 `15`：**`PHP 8.4.29`（默认安装，安全维护中，推荐）**
  * 序号 `16`：`PHP 8.5.14`（安全维护中，内置 OPcache）
  * 序号 `17`：`PHP 8.6.1`（最新分支，安全维护中，内置 OPcache）
  * > **安全提示**：PHP 5.2–8.1 均已停止官方维护（EOL），仅保留用于兼容旧项目，**请勿在公网生产环境使用**。
* **其他核心组件与扩展（最新稳定版）**：
  * **phpMyAdmin**：`5.2.3`
  * **Apache / APR / Nghttp2**：`httpd-2.4.72` / `apr-1.7.6` / `apr-util-1.6.6` / `nghttp2-1.72.0`
  * **Pure-FTPd**：`1.0.55`
  * **Redis & PHPRedis**：`redis-8.12.2` / `phpredis 6.4.0`（PHP 7.4+；PHP 7.0–7.3 自动兼容 `5.3.7`）
  * **Memcached & PHP 扩展**：`memcached-1.6.47` / `php-memcached 3.4.0`（PHP 8.x）
  * **APCu**：`5.2.0`（PHP 7/8）
  * **ImageMagick & Imagick**：`ImageMagick-7.1.2-38` / `imagick 3.8.1`
  * **Swoole**：`6.3.2`（PHP 8.2–8.5；PHP 8.0–8.1 自动使用 `5.1.8`）
  * **基础依赖库**：`libiconv-1.19.1`、`freetype-2.15.0`
* **MySQL / MariaDB**：支持 MySQL 5.1 / 5.5（默认）/ 5.6 / 5.7 / 8.0 / 8.4 与 MariaDB 5.5 / 10.4 / 10.5 / 10.6 / 10.11。

---

## 3. 修改默认版本与自动同步 Release

1. **修改初始 Nginx 安装版本**：需同时修改以下 2 处保持一致：
   * `include/version.sh` 中的 `Nginx_Ver='nginx-1.30.9'`
   * `include/nginx.sh` 中的 `Nginx_Ver="nginx-1.30.9"` 和 `Nginx_Version="1.30.9"`
   * 官方稳定版查看：<https://nginx.org/en/download.html>
2. **修改初始 PHP 安装版本**：
   * 在 `include/version.sh`（序号 `12`–`17`）修改对应的 `Php_Ver='php-8.x.x'`
   * 同步更新 `include/main.sh` 顶部 `PHP_Info` 数组中的显示版本号
   * 官方版本与安全维护周期查看：<https://www.php.net/downloads.php> 与 <https://www.php.net/supported-versions.php>
3. **自动同步至自有 GitHub Releases 镜像**：
   * 将修改后的 `include/version.sh` 提交并 `git push` 到 `master` 分支后，GitHub Actions（`.github/workflows/sync-packages.yml`）会**自动触发**：从官方源拉取新版本源码包、校验完整性与官方 SHA-256，并覆盖更新 `packages-latest` Release。
   * 也可在 GitHub 仓库页面点击 **Actions → Sync Official Packages to Release → Run workflow** 手动触发。
   * 完整的维护、升级与新增 PHP 大版本检查清单详见 [`AGENTS.md`](./AGENTS.md)。

---

## 4. 常用功能说明

**以下操作需在 `lnmp` 安装包目录下执行**

### 升级脚本
执行 `./upgrade.sh` 按提示选择，或直接带参数：
```bash
./upgrade.sh {nginx|mysql|mariadb|php|phpa|m2m|mphp|phpmyadmin}
```
* `nginx`：平滑热升级至任意 Nginx 版本（直接输入版本号即可，如 `1.30.9`）。
* `php` / `phpa`：升级 LNMP 或 LNMPA/LAMP 的 PHP 至指定版本（支持 PHP 8.4 / 8.5 / 8.6）。
* `mphp`：多 PHP 版本同大版本小升级（支持 5.6–8.6，跨大版本直接新装即可）。
* `mysql` / `mariadb` / `m2m`：升级数据库或从 MySQL 迁移至 MariaDB（操作前请务必自行备份数据）。
* `phpmyadmin`：升级 phpMyAdmin（如 `5.2.3`）。

### 扩展插件
执行 `./addons.sh {install|uninstall} {memcached|opcache|redis|apcu|imagemagick|exif|fileinfo|ldap|bz2|sodium|imap|swoole}`：
* **缓存加速**（请勿同时安装多个冲突缓存扩展）：
  * `redis`：安装 Redis 8.12.2 + PHPRedis 6.4.0。
  * `memcached`：可选安装 `php-memcache` 或 `php-memcached` 扩展。
  * `opcache`：配置 OPcache，可通过 `http://yourIP/ocp.php` 管理。
  * `apcu`：安装 APCu 5.2.0，可通过 `http://yourIP/apc.php` 管理。
* **PHP 模块与图像处理**：
  * `exif`、`fileinfo`（需 ≥ 1GB 内存）、`ldap`、`bz2`、`sodium`、`swoole`（支持 PHP 8.2–8.5）、`imageMagick`（安装至 `/usr/local/imagemagick/bin/`）。
  * `imap`：仅适用于 PHP 8.3 及以下版本（PHP 8.4+ 官方已移除内置 `ext/imap`）。

### FTP 与单独安装组件
* 安装 Pure-FTPd：`./pureftpd.sh`，使用 `lnmp ftp {add|list|edit|del|show}` 管理用户。
* 安装多 PHP 版本（仅 LNMP 模式）：`./install.sh mphp`，在 `lnmp vhost add` 时选择，或将虚拟主机配置中的 `include enable-php.conf;` 替换为 `include enable-php8.4.conf;` 等。
* 单独安装 Nginx：`./install.sh nginx`
* 单独安装数据库：`./install.sh db`
* 卸载 LNMP / LNMPA / LAMP：`./uninstall.sh`

### `tools/` 目录辅助工具
* `./tools/reset_mysql_root_password.sh`：重置 MySQL / MariaDB 的 root 密码。
* `./tools/check502.sh`：检测 PHP-FPM 502 异常并自动重启（可配合 crontab）。
* `./tools/cut_nginx_logs.sh`：Nginx 日志切割脚本。
* `./tools/remove_disable_function.sh`：移除 `php.ini` 中的禁用函数。

---

## 5. 无人值守安装参数与版本对照表

通过环境变量即可实现完全无人值守安装：

| 变量名 | 含义 |
| --- | --- |
| `LNMP_Auto` | 设为 `y` 启用无人值守自动安装 |
| `DBSelect` | 数据库版本序号（见下表） |
| `Bin` | MySQL / MariaDB 是否使用官方二进制包安装（`y` 或 `n`，强烈建议设为 `y` 免编译） |
| `DB_Root_Password` | 数据库 root 密码（不安装数据库时可省略） |
| `InstallInnodb` | 是否启用 InnoDB 引擎（`y` 或 `n`，不安装数据库时可省略） |
| `PHPSelect` | PHP 版本序号（见下表） |
| `SelectMalloc` | 内存分配器序号（见下表） |
| `ApacheSelect` | Apache 版本序号（仅 LNMPA / LAMP 模式需要） |
| `ServerAdmin` | 管理员邮箱（仅 LNMPA / LAMP 模式需要） |
| `RHELRepo` | （可选）设为 `local` 时 RHEL 使用本地源 |
| `CheckMirror` | （可选）设为 `n` 用于离线安装模式 |

### 程序版本对应序号

| MySQL / MariaDB 版本 | 序号 | PHP 版本 | 序号 | 内存分配器 | 序号 | Apache 版本 | 序号 |
| :------: | :--: | :------: | :--: | :------: | :--: | :--------: | :--: |
| MySQL 5.1 | `1` | PHP 5.2.17 [EOL] | `1` | 不安装（默认） | `1` | Apache 2.2 | `1` |
| MySQL 5.5（默认） | `2` | PHP 5.3.29 [EOL] | `2` | Jemalloc | `2` | Apache 2.4.72 | `2` |
| MySQL 5.6 | `3` | PHP 5.4.45 [EOL] | `3` | TCMalloc | `3` | | |
| MySQL 5.7 | `4` | PHP 5.5.38 [EOL] | `4` | | | | |
| MySQL 8.0 | `5` | PHP 5.6.40 [EOL] | `5` | | | | |
| MySQL 8.4 LTS | `6` | PHP 7.0.33 [EOL] | `6` | | | | |
| MariaDB 5.5 | `7` | PHP 7.1.33 [EOL] | `7` | | | | |
| MariaDB 10.4 | `8` | PHP 7.2.34 [EOL] | `8` | | | | |
| MariaDB 10.5 | `9` | PHP 7.3.33 [EOL] | `9` | | | | |
| MariaDB 10.6 | `10` | PHP 7.4.33 [EOL] | `10` | | | | |
| MariaDB 10.11 | `11` | PHP 8.0.30 [EOL] | `11` | | | | |
| 不安装数据库 | `0` | PHP 8.1.34 [EOL] | `12` | | | | |
| | | PHP 8.2.37 [2026-12-31 EOL] | `13` | | | | |
| | | PHP 8.3.38（推荐） | `14` | | | | |
| | | **PHP 8.4.29（默认/推荐）** | `15` | | | | |
| | | PHP 8.5.14（推荐） | `16` | | | | |
| | | PHP 8.6.1（最新） | `17` | | | | |

---

## 6. 状态管理、虚拟主机与目录说明

### 服务状态管理
* LNMP / LNMPA / LAMP：`lnmp {start|stop|reload|restart|kill|status}`
* Nginx：`lnmp nginx` 或 `/etc/init.d/nginx {start|stop|reload|restart}`
* MySQL / MariaDB：`lnmp mysql` / `lnmp mariadb {start|stop|restart|reload|status}`
* PHP-FPM：`lnmp php-fpm` 或 `/etc/init.d/php-fpm {start|stop|quit|restart|reload|logrotate}`
* Pure-FTPd：`lnmp pureftpd {start|stop|restart|kill|status}`
* Apache：`lnmp httpd {start|stop|restart|graceful|configtest|status}`

### 虚拟主机与证书管理
* 虚拟主机：`lnmp vhost {add|list|del}`
* 数据库管理：`lnmp database {add|list|edit|del}`
* FTP 管理：`lnmp ftp {add|list|edit|del|show}`
* 单域名 SSL：`lnmp ssl add`
* 泛域名 SSL：`lnmp dnsssl {ali|cf|dp|he|gd|aws|namecheap|namesilo}`

### 常用目录与配置文件
* **程序目录**：Nginx `/usr/local/nginx/`、MySQL `/usr/local/mysql/`、MariaDB `/usr/local/mariadb/`、PHP `/usr/local/php/`、多 PHP `/usr/local/php8.x/`、扩展配置 `/usr/local/php/conf.d/`
* **网站与日志**：默认站点 `/home/wwwroot/default/`、phpMyAdmin `/home/wwwroot/default/phpmyadmin/`、Nginx 日志 `/home/wwwlogs/`
* **主配置文件**：Nginx `/usr/local/nginx/conf/nginx.conf`、MySQL/MariaDB `/etc/my.cnf`、PHP `/usr/local/php/etc/php.ini`、PHP-FPM `/usr/local/php/etc/php-fpm.conf`
* **管理页面**：`http://yourIP/phpmyadmin/`、`http://yourIP/phpinfo.php`、`http://yourIP/p.php`、`http://yourIP/ocp.php`、`http://yourIP/apc.php`

---

## 7. `lnmp.conf` 配置文件参数说明

| 参数名称 | 参数说明 | 默认值 / 示例 |
| :---: | --- | --- |
| `GitHub_Mirror` | 自有 GitHub Releases 全球加速源 | 默认 `https://github.com/zhouLife/lnmp/releases/download/packages-latest`，失败自动回退官方源；留空 `''` 可关闭 |
| `country` | 服务器所在区域 | 默认 `US`；中国大陆 VPS 可改为 `CN`（MariaDB 使用 USTC 镜像） |
| `Nginx_Modules_Options` | 附加 Nginx 编译参数或第三方模块 | 如 `--add-module=/path/to/module` |
| `PHP_Modules_Options` | 附加 PHP 编译参数 | 需提前安装对应系统依赖包 |
| `MySQL_Data_Dir` | MySQL 数据目录 | 默认 `/usr/local/mysql/var` |
| `MariaDB_Data_Dir` | MariaDB 数据目录 | 默认 `/usr/local/mariadb/var` |
| `Default_Website_Dir` | 默认虚拟主机网站目录 | 默认 `/home/wwwroot/default` |
| `Enable_Nginx_Openssl` | Nginx 静态编译新版 OpenSSL | 默认 `y`（Nginx 1.25+ 自动使用 OpenSSL 3.5 LTS，支持 HTTP/2 与 HTTP/3） |
| `Enable_Ngx_FancyIndex` | 编译安装 FancyIndex 模块 | 默认 `n`（`0.6.0`，自动从 GitHub 官方源下载） |
| `Enable_Swap` | 低内存自动创建 Swap 交换分区 | 默认 `y`（512MB / 1GB 小内存 VPS 务必保持 `y`） |
| `Enable_PHP_Exif` | 编译开启 PHP `exif` 模块 | 默认 `n`，改为 `y` 开启 |
| `Enable_PHP_Fileinfo` | 编译开启 PHP `fileinfo` 模块 | 默认 `n`（需 ≥ 1GB 内存） |
| `Enable_PHP_Ldap` | 编译开启 PHP `ldap` 模块 | 默认 `n`，改为 `y` 开启 |
| `Enable_PHP_Bz2` | 编译开启 PHP `bz2` 模块 | 默认 `n`，改为 `y` 开启 |
| `Enable_PHP_Sodium` | 编译开启 PHP `sodium` 模块 | 默认 `n`，PHP 7.2+ 支持 |
| `Enable_PHP_Imap` | 编译开启 PHP `imap` 模块 | 默认 `n`（PHP 8.4+ 官方已移除内置支持，脚本自动跳过） |

---

## 8. 问题反馈

本魔改版已对软件版本、下载源与编译逻辑做了大量重构与安全更新。如使用过程中遇到问题或需要适配新版本，请直接在本仓库提交 [GitHub Issue](https://github.com/zhouLife/lnmp/issues)。
