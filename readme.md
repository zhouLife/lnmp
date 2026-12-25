# LNMP一键安装包 魔改版 - Readme

## LNMP一键安装包是什么?

LNMP一键安装包是一个用Linux Shell编写的可以为CentOS/RHEL/Fedora/Debian/Ubuntu/Raspbian/Deepin/Alibaba/Amazon/Mint/Oracle/Rocky/Alma/Kali/UOS/银河麒麟/openEuler/Anolis OS Linux VPS或独立主机安装LNMP(Nginx/MySQL/PHP)、LNMPA(Nginx/MySQL/PHP/Apache)、LAMP(Apache/MySQL/PHP)生产环境的Shell程序。

## 魔改版和原版有什么区别？

* 删除下载镜像，所有软件包均从软件官方镜像获取。去除所有与以下域名有关的操作："lnmp.com"、"lnmp.org"、"vpser.net"、"vpser*.net"、"vpszt.net"
* 由于去除的lnmp.org的下载镜像，中国大陆用户不友好请自行解决。
* 去除了自动获取服务器所在地，相关设置移动至lnmp.conf > " country='US' " 默认US。大陆用户可以修改将US为CN，mariadb将从USTC镜像获取。
* 由于去除了下载镜像，SourceGuardian以及ionCube安装失效，如有需求可以通过修改lnmp.conf中" Download_Mirror='https://soft.vpser.net' "恢复lnmp.org下载镜像即可安装。
* Nginx Lua以及Zend无法在线获取，可以在release下载自带lua以及zend的包安装。
* **自有 GitHub Releases 全球加速镜像（零第三方投毒风险）**：
  * 内置 GitHub Actions 工作流（`.github/workflows/sync-packages.yml`）：自动从各软件官方源拉取核心依赖、Nginx、OpenSSL、PHP 8.2–8.6、phpMyAdmin、Apache、Pure-FTPd、Redis、Memcached、ImageMagick、Swoole 等源码包，自动校验压缩包完整性与 `php.net` 官方 SHA-256 哈希，并发布到本仓库的 `packages-latest` Release（底层为 Fastly 全球 CDN，东京/香港/孟买/欧美均可高速直连）。
  * 安装脚本通过 `lnmp.conf` 中的 `GitHub_Mirror` **优先从自有 GitHub Releases 加速下载**，若遇到未收录的历史版本或网络不可达，会在 10 秒超时后**自动无缝回退到软件官方源**。
  * 每次更新 `include/version.sh` 并推送到 `master` 时，工作流会自动重新同步最新包；也可在 GitHub 仓库 `Actions -> Sync Official Packages to Release -> Run workflow` 手动触发。如需关闭加速源直连官网，在 `lnmp.conf` 中设置 `GitHub_Mirror=''` 即可。
* **默认软件版本与安全更新（2026-12 更新）**：
  * **Nginx**：默认安装最新稳定版 **`nginx-1.30.9`**，配套 **OpenSSL `3.5.10` LTS**（原生支持 HTTP/3 QUIC 与 0-RTT），`ngx-fancyindex` 升级至 `0.6.0` 并修复官方 GitHub 下载源。
  * **PHP**：默认安装最新安全修复版 **`PHP 8.4.29`**，完整支持安装、升级与多版本共存（`./install.sh mphp` / `./upgrade.sh mphp`）到 **PHP 8.2.37 / 8.3.38 / 8.4.29 / 8.5.14 / 8.6.1**。
  * **安全漏洞修复说明**：上述 PHP 8.2–8.6 版本均已更新至 **2026 年 12 月 17 日**官方安全发布版，修复了 2026 年下半年披露的多项高危/严重安全漏洞（包括 `CVE-2026-151113`、`CVE-2026-150630`、`CVE-2026-150691`、`CVE-2026-151070`、`CVE-2026-128988` 等）。
    * 生产环境**强烈建议选择 PHP 8.3.38 / 8.4.29（默认）/ 8.5.14 / 8.6.1**。
    * PHP 8.2.37 虽已包含 2026-12-17 安全补丁，但 8.2 分支将于 2026-12-31 停止官方安全维护，建议尽快迁移至 8.3+。
    * PHP 5.2–8.1 均已停止官方维护（EOL），仅保留用于兼容旧项目，**请勿在公网生产环境使用**。
  * **PHP 8.4+ / 8.5+ 编译适配**：PHP 8.4 起官方移除了内置 `imap` 扩展（脚本已自动跳过）；PHP 8.5 / 8.6 起 OPcache 已内置到 PHP 核心（编译脚本与 `./addons.sh install opcache` 已同步适配，不再传递已移除的 `--enable-opcache` 参数和 `zend_extension="opcache.so"`）。
  * **其他核心组件与扩展升级至最新稳定版**：
    * **phpMyAdmin**：`5.2.3`
    * **Apache / APR / Nghttp2**：`httpd-2.4.72` / `apr-1.7.6` / `apr-util-1.6.6` / `nghttp2-1.72.0`
    * **Pure-FTPd**：`1.0.55`
    * **Redis & PHPRedis**：`redis-8.12.2` / `phpredis 6.4.0`（PHP 7.4+；PHP 7.0–7.3 自动兼容 `5.3.7`）
    * **Memcached & PHP 扩展**：`memcached-1.6.47` / `php-memcached 3.4.0`（PHP 8.x）
    * **APCu**：`5.2.0`（PHP 7/8）
    * **ImageMagick & Imagick**：`ImageMagick-7.1.2-38`（修复为 GitHub 官方 Release 源）/ `imagick 3.8.1`
    * **Swoole**：`6.3.2`（PHP 8.2–8.5；PHP 8.0–8.1 自动使用 `5.1.8`）
    * **基础依赖库**：`libiconv-1.19.1`、`freetype-2.15.0`
  * **MySQL / MariaDB**：保持原版默认选项不变。
* 虽然并没有修改脚本的逻辑，但是使用魔改版请不要去 https://bbs.vpser.net/forum-25-1.html 反馈。

## LNMP一键安装包有哪些功能？

支持自定义Nginx、PHP编译参数及网站和数据库目录、支持生成Let's Ecrypt/ZeroSSL/BuyPass免费SSL证书、支持无人值守、LNMP模式支持多PHP版本、支持单独安装Nginx/MySQL/MariaDB/Pureftpd服务器，同时提供一些实用的辅助工具如：虚拟主机管理、FTP用户管理、Nginx、MySQL/MariaDB、PHP的升级、常见PHP模块exif、fileinfo、ldap、bz2、sodium、imap和swoole的一键安装、常用缓存组件Redis/Xcache等的安装、重置MySQL root密码、502自动重启、日志切割、SSH防护DenyHosts/Fail2Ban、备份等许多实用脚本。

* LNMP官网：<https://lnmp.org>
* 作者: licess <admin@lnmp.org>
* 问题反馈&技术支持论坛：<https://bbs.lnmp.com/forum-25-1.html>
* 打赏捐赠：<https://lnmp.org/donation.html>

## VPS 安装步骤

> **环境要求**：建议使用 **root** 用户执行；推荐使用 Debian 11/12/13、Ubuntu 22.04/24.04、Rocky/AlmaLinux 8/9 等主流 Linux 发行版；建议内存 ≥ 1GB（编译 PHP 8.x + MySQL 8.0 建议 ≥ 2GB 或保持 `lnmp.conf` 中 `Enable_Swap='y'`）。

### 第 1 步：更新系统并安装 `git` 与 `screen`

* **Debian / Ubuntu**：
```bash
apt-get update && apt-get install -y git screen
```
* **CentOS / Rocky / AlmaLinux / RHEL / Fedora**：
```bash
yum install -y git screen
```

### 第 2 步：创建 `screen` 会话（防止编译中途 SSH 断开）

```bash
screen -S lnmp
```
> 若安装过程中 SSH 断线，重新登录后执行 `screen -r lnmp` 即可回到安装界面。

### 第 3 步：克隆本仓库并进入目录

```bash
git clone https://github.com/zhouLife/lnmp.git && cd lnmp
```
* **可选配置**：如需自定义安装目录、开启扩展或中国大陆 VPS 使用 USTC MariaDB 镜像，可在安装前编辑 `lnmp.conf`（例如将 `country='US'` 改为 `country='CN'`）：
```bash
vim lnmp.conf
```
* **可选（带 Lua / Zend 离线包）**：如从 Release 下载了 `lnmp-lua-zend.tar.gz`：
```bash
tar -xzf lnmp-lua-zend.tar.gz && cd lnmp
```

### 第 4 步：执行一键安装

#### 方式 A：交互式安装（推荐）
```bash
./install.sh lnmp
```
> 如需 LNMPA 或 LAMP 架构，将 `lnmp` 替换为 `lnmpa` 或 `lamp` 即可。

按终端提示依次选择：
1. **数据库版本**：保持默认或按需选择（例如 MySQL 5.7 / 8.0 / 8.4 或 MariaDB 10.6 / 10.11，输入 `0` 为不安装数据库）。
2. **MySQL root 密码**：设置你的数据库 root 密码（留空会随机生成）。
3. **InnoDB 引擎**：直接回车默认启用（`Y`）。
4. **PHP 版本**：直接回车默认安装 **`15: PHP 8.4.29`**（安全无漏洞版），也可选择 `14`（PHP 8.3.38）、`16`（PHP 8.5.14）或 `17`（PHP 8.6.1）。
5. **内存分配器**：直接回车默认 `1`（不安装），或按需选 `2`（Jemalloc）。
6. 确认配置后按任意键开始自动编译安装（耗时约 15–40 分钟，视 VPS CPU 与网络而定）。

#### 方式 B：无人值守一键安装（示例：Nginx 1.30.9 + 默认 MySQL 二进制包 + PHP 8.4.29）
```bash
LNMP_Auto="y" DBSelect="2" Bin="y" DB_Root_Password="请修改为你的强密码" InstallInnodb="y" PHPSelect="15" SelectMalloc="1" ./install.sh lnmp
```
> 提示：已默认开启 `Bin="y"`（x86_64 下 10 秒解压安装 MySQL 二进制包，免去 20–40 分钟源码编译）；如使用 **ARM64 / AWS Graviton** 机型，建议将 `DBSelect="2"` 改为 `DBSelect="5"`（MySQL 8.0，支持 ARM64 官方二进制包）。

### 第 5 步：验证安装与建站

安装完成后终端会显示 `Install lnmp V2.1 completed! enjoy it.`，可执行以下命令核验版本与状态：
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

> 若编译失败，可查看 `/root/lnmp-install.log` 排查报错。**原版详细教程参考：<https://lnmp.org/install.html>**

## 修改初始NGINX安装版本 以及修改PHP初始安装版本

### 默认内置版本一览（2026-12）
* **Nginx（最新稳定版）**：`nginx-1.30.9`（默认搭配 `openssl-3.5.10` LTS）
* **PHP（推荐安全无漏洞版本）**：
  * 序号 `13`：`php-8.2.37`（含 2026-12-17 安全修复，2026-12-31 停止安全支持）
  * 序号 `14`：`php-8.3.38`（安全维护中）
  * 序号 `15`：`php-8.4.29`（**默认安装**，安全维护中）
  * 序号 `16`：`php-8.5.14`（安全维护中，内置 OPcache）
  * 序号 `17`：`php-8.6.1`（最新主分支，安全维护中，内置 OPcache）
* **Web / 管理 / 扩展组件（最新稳定版）**：`phpMyAdmin 5.2.3`、`Apache 2.4.72`、`Pure-FTPd 1.0.55`、`Redis 8.12.2` / `PHPRedis 6.4.0`、`Memcached 1.6.47` / `PHP8-Memcached 3.4.0`、`APCu 5.2.0`、`ImageMagick 7.1.2-38` / `Imagick 3.8.1`、`Swoole 6.3.2`
* **MySQL / MariaDB**：保持默认选项（交互安装默认序号 `2`，可按需选择 MySQL 5.7 / 8.0 / 8.4 或 MariaDB 10.4–10.11）。

### 手动修改默认版本号与自动同步 Release 的方法
1. **修改初始 Nginx 安装版本**：需要同时修改以下 2 处保持一致：
   * `include/version.sh` 中的 `Nginx_Ver='nginx-1.30.9'`
   * `include/nginx.sh` 中的 `Nginx_Ver="nginx-1.30.9"` 和 `Nginx_Version="1.30.9"`
   * Nginx 官方稳定版版本号查看：<https://nginx.org/en/download.html>
2. **修改初始 PHP 安装版本**：
   * 在 `include/version.sh`（第 85–99 行附近，序号 `12`–`17`）修改对应的 `Php_Ver='php-8.x.x'`
   * 同时同步更新 `include/main.sh` 顶部 `PHP_Info` 数组中的显示版本号
   * PHP 官方版本号与安全维护周期查看：<https://www.php.net/downloads.php> 与 <https://www.php.net/supported-versions.php>
3. **自动同步至自有 GitHub Releases 镜像**：
   * 只需将修改后的 `include/version.sh` 提交并 `git push` 到 `master` 分支，GitHub Actions（`.github/workflows/sync-packages.yml`）就会**自动触发**：从各软件官方源重新拉取新版本源码包、校验完整性与官方 SHA-256，并自动覆盖更新 `packages-latest` Release。
   * 也可随时在 GitHub 仓库页面点击 **Actions → Sync Official Packages to Release → Run workflow** 手动触发同步。
   * 详细的版本升级与新增 PHP 大版本开发规范已记录在仓库根目录的 [`AGENTS.md`](./AGENTS.md) 中，方便本人或其他人 / AI 助手直接按规范维护。


## 常用功能说明

**以下操作需在lnmp安装包目录下执行，如lnmp2.1**

### 自定义参数
lnmp.conf配置文件，可以修改lnmp.conf自定义下载服务器地址、网站/数据库目录及添加nginx模块和php编译参数；不论安装升级都会调用该文件里的设置(如果修改了默认的参数建议备份此文件)；

### FTP服务器
执行：`./pureftpd.sh` 安装，可使用 `lnmp ftp {add|list|del}` 进行管理。

### 升级脚本：
执行：`./upgrade.sh` 按提示进行选择
也可以直接带参数：`./upgrade.sh {nginx|mysql|mariadb|php|phpa|m2m|phpmyadmin}`
* 参数: nginx   可升级至任意Nginx版本。
* 参数: mysql   可升级至任意MySQL版本，MySQL升级风险较大，虽然会自动备份数据，依然建议自行再备份一下。
* 参数: mariadb 可升级已安装的Mariadb，虽然会自动备份数据，依然建议自行再备份一下。
* 参数: m2m     可从MySQL升级至Mariadb，虽然会自动备份数据，依然建议自行再备份一下。
* 参数: php     仅适用于LNMP，可升级至大部分PHP版本。
* 参数: phpa    可升级LNMPA/LAMP的PHP至大部分版本。
* 参数: mphp    多PHP版本升级工具，只支持7.2.x-7.2.x类似小版本升级，大版本直接新装即可；
* 参数: phpmyadmin    可升级phpMyadmin。

### 扩展插件
执行: `./addons.sh {install|uninstall} {eaccelerator|xcache|memcached|opcache|redis|apcu|imagemagick|ioncube|exif|fileinfo|ldap|bz2|sodium|imap|swoole}`
以下为扩展插件安装使用说明
#### 缓存加速：
* 参数: xcache 安装时需选择版本和设置密码，http://yourIP/xcache/ 进行管理，用户名 admin，密码为安装xcache时设置的。
* 参数: redis  安装redis
* 参数: memcached 可选择php-memcache或php-memcached扩展。
* 参数: opcache 可访问 http://yourIP/ocp.php 进行管理。
* 参数: eaccelerator 安装。
* 参数: apcu 安装apcu php扩展，支持php7，可访问 http://yourIP/apc.php 进行管理。 
**请勿安装多个缓存类扩展模块，多个可能导致网站出现问题 ！**
#### PHP组件/模块：
* 参数：exif   图片exif信息读取模块。
* 参数：fileinfo   文件MIME类型编码读取模块，安装要求至少有1GB以上内存，否则可能会安装失败。
* 参数：ldap    LDAP扩展。
* 参数：bz2     bz2压缩扩展模块。
* 参数：imap    imap模块。
* 参数：swoole  PHP协程框架模块，第三方模块不支持通过lnmp.conf开启安装。

#### 图像处理：
* imageMagick安装卸载执行：`./addons.sh {install|uninstall} imageMagick` imageMagick路径：/usr/local/imagemagick/bin/。

#### 解密：
* IonCube安装执行：`./addons.sh {install|uninstall} ionCube`。
* Sodium加密库扩展模块安装/卸载执行：`./addons.sh {install|uninstall} sodium `，一般微信支付之类的需要使用，PHP 7.2以下版本不支持通过lnmp.conf开启安装。
* SourceGuardian Loader加密库扩展模块安装/卸载执行：`./addons.sh {install|uninstall} sg `，SourceGuardian加密的PHP文件需要使用此组件解码运行。

#### 其他常用脚本：
* 可选1，多PHP版本安装执行：`./install.sh mphp` 可以安装多个PHP版本 ，只支持LNMP模式，lnmp vhost add时进行选择或使用时需要将nginx虚拟主机配置文件里的include enable-php.conf替换为 include enable-php5.6.conf 即可前面的5.6换成你刚才安装的PHP的大版本号5.* 或7.0之类的。
* 可选2，数据库安装执行：`./install.sh db` 可以直接单独安装MySQL或MariaDB数据库。
* 可选3，Nginx安装执行：`./install.sh nginx`可以直接单独安装Nginx。
**以下工具在lnmp安装包tools目录下**可拷贝到其他目录下运行
* 可选4，执行：`./reset_mysql_root_password.sh` 可重置MySQL/MariaDB的root密码。
* 可选5，执行：`./check502.sh`  可检测php-fpm是否挂掉,502报错时重启，配合crontab使用。
* 可选6，执行：`./cut_nginx_logs.sh` 日志切割脚本。
* 可选7，执行：`./remove_disable_function.sh` 运行此脚本可删掉禁用函数。

### 无人值守安装

**无人值守命令生成工具：<https://lnmp.org/auto.html>**
* 设置如下环境变量即可完全无人值守安装

变量名 | 变量值含义
--- | ---
LNMP_Auto | 启用无人值守自动安装
DBSelect | 数据库版本序号
DB_Root_Password | 数据库root密码（不可为空），不安装数据库时可不加该参数
InstallInnodb | 是否安装Innodb引擎，y 或 n ，不安装数据库时可不加该参数
PHPSelect | PHP版本序号
SelectMalloc | 内存分配器版本序号
ApacheSelect | Apache版本序号，仅LNMPA和LAMP模式需添加该参数
ServerAdmin | 管理员邮箱，仅LNMPA和LAMP模式需添加该参数
RHELRepo | (非必选)设为 local 时，RHEL使用本地源，不设置源为163 centos源
CheckMirror | (非必选)安装时不检查下载镜像，方便无网络安装
Bin | (非必选)MySQL 5.7-8.0/MariaDB使用二进制方式安装，y 或 n，默认使用二进制方式安装,离线默认使用源码编译安装

* 各程序版本对应序号

MySQL/MariaDB版本 | 对应序号 | PHP版本 | 对应序号 | 内存分配器 | 对应序号 | Apache版本 | 对应序号
:------: | :------: | :------: | :------: | :------: | :--------: | :--------: | :--------:
MySQL 5.1 | 1 | PHP 5.2.17 [EOL] | 1 | 不安装 | 1 | Apache 2.2 | 1
MySQL 5.5 (默认) | 2 | PHP 5.3.29 [EOL] | 2 | Jemalloc | 2 | Apache 2.4 | 2
MySQL 5.6 | 3 | PHP 5.4.45 [EOL] | 3 | TCMalloc | 3 | |
MySQL 5.7 | 4 | PHP 5.5.38 [EOL] | 4 | | | |
MySQL 8.0 | 5 | PHP 5.6.40 [EOL] | 5 | | | |
MySQL 8.4 | 6 | PHP 7.0.33 [EOL] | 6 | | | |
MariaDB 5.5 | 7 | PHP 7.1.33 [EOL] | 7 | | | |
MariaDB 10.4 | 8 | PHP 7.2.34 [EOL] | 8 | | | |
MariaDB 10.5 | 9 | PHP 7.3.33 [EOL] | 9 | | | |
MariaDB 10.6 | 10 | PHP 7.4.33 [EOL] | 10 | | | |
MariaDB 10.11 | 11 | PHP 8.0.30 [EOL] | 11 | | | |
不安装数据库 | 0 | PHP 8.1.34 [EOL] | 12 | | | |
| | | PHP 8.2.37 [2026-12-31 EOL] | 13 | | | |
| | | PHP 8.3.38 (推荐) | 14 | | | |
| | | **PHP 8.4.29 (默认/推荐)** | 15 | | | |
| | | PHP 8.5.14 (推荐) | 16 | | | |
| | | PHP 8.6.1 (最新) | 17 | | | |

* 以 LNMP 模式安装默认数据库（MySQL 5.5）、MySQL root 密码设置为 `your_password`、启用 InnoDB、安装 **PHP 8.4.29（无漏洞安全版）**、Nginx 1.30.9、不安装内存分配器为例，先执行 `screen -S lnmp`，再克隆本仓库：

`git clone https://github.com/zhouLife/lnmp.git && cd lnmp`

然后设置无人值守参数并安装：

`LNMP_Auto="y" DBSelect="2" Bin="y" DB_Root_Password="your_password" InstallInnodb="y" PHPSelect="15" SelectMalloc="1" ./install.sh lnmp`

(如果缺失参数的话还是会有要求选择缺失选项的提示；如需安装 PHP 8.5.14 或 PHP 8.6.1，将 `PHPSelect` 改为 `16` 或 `17` 即可；ARM64 机型建议 `DBSelect="5" Bin="y"` 安装 MySQL 8.0 二进制包)。

### 卸载
* 卸载LNMP、LNMPA或LAMP可执行：`./uninstall.sh` 按提示选择即可卸载。

## 状态管理
* LNMP/LNMPA/LMAP状态管理：`lnmp {start|stop|reload|restart|kill|status}`
* Nginx状态管理：`lnmp nginx或/etc/init.d/nginx {start|stop|reload|restart}`
* MySQL状态管理：`lnmp mysql或/etc/init.d/mysql {start|stop|restart|reload|force-reload|status}`
* MariaDB状态管理：`lnmp mariadb或/etc/init.d/mariadb {start|stop|restart|reload|force-reload|status}`
* PHP-FPM状态管理：`lnmp php-fpm或/etc/init.d/php-fpm {start|stop|quit|restart|reload|logrotate}`
* PureFTPd状态管理：`lnmp pureftpd或/etc/init.d/pureftpd {start|stop|restart|kill|status}`
* Apache状态管理：`lnmp httpd或/etc/init.d/httpd {start|stop|restart|graceful|graceful-stop|configtest|status}`

## 虚拟主机管理
* 添加：`lnmp vhost add`
* 删除：`lnmp vhost del`
* 列出：`lnmp vhost list`
* 数据库管理：`lnmp database {add|list|edit|del}`
* FTP用户管理：`lnmp ftp {add|list|edit|del|show}`
* SSL添加：`lnmp ssl add`
* 通配符/泛域名SSL添加：`lnmp dnsssl {ali|cf|dp|he|gd|aws|namecheap|namesilo}` 需依赖域名dns api

## 相关图形界面
* PHPMyAdmin：http://yourIP/phpmyadmin/
* phpinfo：http://yourIP/phpinfo.php
* PHP探针：http://yourIP/p.php
* Xcache管理界面：http://yourIP/xcache/
* Zend Opcache管理界面：http://yourIP/ocp.php
* apcu管理界面：http://yourIP/apc.php

## LNMP相关目录文件

### 目录位置
* Nginx：/usr/local/nginx/
* MySQL：/usr/local/mysql/
* MariaDB：/usr/local/mariadb/
* PHP：/usr/local/php/
* 多PHP目录：/usr/local/php5.6/ 版本号随安装版本不同而不同
* PHP扩展插件配置文件目录：/usr/local/php/conf.d/
* PHPMyAdmin：/home/wwwroot/default/phpmyadmin/
* 默认虚拟主机网站目录：/home/wwwroot/default/
* Nginx日志目录：/home/wwwlogs/

### 配置文件：
* Nginx主配置文件：/usr/local/nginx/conf/nginx.conf
* MySQL/MariaDB配置文件：/etc/my.cnf
* PHP配置文件：/usr/local/php/etc/php.ini
* PHP-FPM配置文件：/usr/local/php/etc/php-fpm.conf
* PureFtpd配置文件：/usr/local/pureftpd/etc/pure-ftpd.conf
* Apache配置文件：/usr/local/apache/conf/httpd.conf

### lnmp.conf 配置文件参数说明

| 参数名称 | 参数介绍 | 例子 |
| :-------: | :---------: | :--------: | 
|Download_Mirror|下载镜像|一般默认，已移除 vpser.net，所有包走自有 GitHub Releases 或官方源|
|GitHub_Mirror|自有 GitHub Releases 全球加速源|默认 `https://github.com/zhouLife/lnmp/releases/download/packages-latest`，拉取失败自动回退官方源；留空 `''` 可关闭|
|Nginx_Modules_Options|添加Nginx模块或其他编译参数|--add-module=/第三方模块源码目录|
|PHP_Modules_Options|添加PHP模块或编译参数|--enable-exif 有些模块需提前安装好依赖包|
|MySQL_Data_Dir|MySQL数据库目录设置|默认/usr/local/mysql/var|
|MariaDB_Data_Dir|MariaDB数据库目录设置|默认/usr/local/mariadb/var|
|Default_Website_Dir|默认虚拟主机网站目录位置|默认/home/wwwroot/default|
|Enable_Nginx_Openssl|Nginx是否使用新版openssl|默认 y，建议不修改，Nginx 1.25+ 自动使用 OpenSSL 3.5 LTS 并开启 HTTP/2 与 HTTP/3|
|Enable_Nginx_Lua|是否为Nginx安装lua支持|默认n，安装lua可以使用一些基于lua的waf网站防火墙|
|Enable_Ngx_FancyIndex|是否按fancyIndex模块|默认n，fancyIndex是一个第三方目录索引模块（0.6.0）|
|Enable_Swap|是否添加SWAP|默认y，当内存不足时可提高编译安装成功概率|
|Enable_PHP_Exif|是否添加PHP exif模块|默认n，更改为y即安装|
|Enable_PHP_Fileinfo|是否添加PHP fileinfo模块|默认n，更改为y即安装，需1GB以上内存|
|Enable_PHP_Ldap|是否添加PHP ldap模块|默认n，更改为y即安装|
|Enable_PHP_Bz2|是否添加PHP bz2模块|默认n，更改为y即安装|
|Enable_PHP_Sodium|是否添加PHP sodium模块，PHP 7.2以下不支持lnmp.conf开启安装|默认n，更改为y即安装|
|Enable_PHP_Imap|是否添加PHP imap模块（PHP 8.4+ 官方已移除内置支持，脚本会自动跳过）|默认n，更改为y即安装|

## 技术支持

**技术支持论坛：<https://bbs.lnmp.com/forum-25-1.html>**
