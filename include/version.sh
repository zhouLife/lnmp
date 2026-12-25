#!/usr/bin/env bash

Autoconf_Ver='autoconf-2.13'
Libiconv_Ver='libiconv-1.19.1'
LibMcrypt_Ver='libmcrypt-2.5.8'
Mcypt_Ver='mcrypt-2.6.8'
Mhash_Ver='mhash-0.9.9.9'
Freetype_Ver='freetype-2.7'
Freetype_New_Ver='freetype-2.15.0'
Curl_Ver='curl-7.62.0'
Pcre_Ver='pcre-8.45'
Jemalloc_Ver='jemalloc-5.3.0'
TCMalloc_Ver='gperftools-2.9.1'
Libunwind_Ver='libunwind-1.2.1'
Libicu4c_Ver='icu4c-58_3'
Boost_Ver='boost_1_59_0'
Boost_New_Ver='boost_1_67_0'
Openssl_Ver='openssl-1.0.2u'
Openssl_New_Ver='openssl-1.1.1w'
Openssl_3_Ver='openssl-3.5.10'
Nghttp2_Ver='nghttp2-1.72.0'
Libzip_Ver='libzip-1.3.2'
Luajit_Ver='luajit2-2.1-20230119'
LuaNginxModule='lua-nginx-module-0.10.26'
LuaRestyCore='lua-resty-core-0.1.28'
LuaRestyLrucache='lua-resty-lrucache-0.13'
NgxDevelKit='ngx_devel_kit-0.3.3'
# ========================================================================
# ⚠️ 【重要魔改说明】：手动指定/升级 Nginx 版本号注意事项
# ========================================================================
#以后需要升级或修改 Nginx 初始安装版本时，必须【同时修改以下2个文件】：
#    ① 本文件 (include/version.sh)：
#       修改下方的 Nginx_Ver='nginx-X.XX.X'，用于控制前端菜单显示和下载包名组装。
#    ② 核心编译文件 (include/nginx.sh)：
#       找到 Install_Nginx() 函数，在入口处同步修改硬编码拦截变量 Nginx_Ver 和 Nginx_Version。
#       (必须修改 nginx.sh 是为了在编译前最后一毫秒强行拦截并钉死版本，防止官方自带的 
#        二进制工具 version_compare 在内存中恶意将版本号篡改覆盖为 Mainline 版)。
# ========================================================================
Nginx_Ver='nginx-1.30.9'
NgxFancyIndex_Ver='ngx-fancyindex-0.6.0'
if [ "${DBSelect}" = "1" ]; then
    Mysql_Ver='mysql-5.1.73'
elif [ "${DBSelect}" = "2" ]; then
    Mysql_Ver='mysql-5.5.62'
elif [ "${DBSelect}" = "3" ]; then
    Mysql_Ver='mysql-5.6.51'
elif [ "${DBSelect}" = "4" ]; then
    Mysql_Ver='mysql-5.7.44'
elif [ "${DBSelect}" = "5" ]; then
    Mysql_Ver='mysql-8.0.39'
elif [ "${DBSelect}" = "6" ]; then
    Mysql_Ver='mysql-8.4.2'
elif [ "${DBSelect}" = "7" ]; then
    Mariadb_Ver='mariadb-5.5.68'
elif [ "${DBSelect}" = "8" ]; then
    Mariadb_Ver='mariadb-10.4.34'
elif [ "${DBSelect}" = "9" ]; then
    Mariadb_Ver='mariadb-10.5.26'
elif [ "${DBSelect}" = "10" ]; then
    Mariadb_Ver='mariadb-10.6.19'
elif [ "${DBSelect}" = "11" ]; then
    Mariadb_Ver='mariadb-10.11.9'
fi
if [ "${PHPSelect}" = "1" ]; then
    Php_Ver='php-5.2.17'
elif [ "${PHPSelect}" = "2" ]; then
    Php_Ver='php-5.3.29'
elif [ "${PHPSelect}" = "3" ]; then
    Php_Ver='php-5.4.45'
elif [ "${PHPSelect}" = "4" ]; then
    Php_Ver='php-5.5.38'
elif [ "${PHPSelect}" = "5" ]; then
    Php_Ver='php-5.6.40'
elif [ "${PHPSelect}" = "6" ]; then
    Php_Ver='php-7.0.33'
elif [ "${PHPSelect}" = "7" ]; then
    Php_Ver='php-7.1.33'
elif [ "${PHPSelect}" = "8" ]; then
    Php_Ver='php-7.2.34'
elif [ "${PHPSelect}" = "9" ]; then
    Php_Ver='php-7.3.33'
elif [ "${PHPSelect}" = "10" ]; then
    Php_Ver='php-7.4.33'
elif [ "${PHPSelect}" = "11" ]; then
    Php_Ver='php-8.0.30'
elif [ "${PHPSelect}" = "12" ]; then
    Php_Ver='php-8.1.34'
elif [ "${PHPSelect}" = "13" ]; then
    Php_Ver='php-8.2.37'
elif [ "${PHPSelect}" = "14" ]; then
    Php_Ver='php-8.3.38'
# ===== PHP 8.4 / 8.5 / 8.6 最新无漏洞安全版本 (2026-12-17 安全发布) =====
elif [ "${PHPSelect}" = "15" ]; then
    Php_Ver='php-8.4.29'
elif [ "${PHPSelect}" = "16" ]; then
    Php_Ver='php-8.5.14'
elif [ "${PHPSelect}" = "17" ]; then
    Php_Ver='php-8.6.1'
fi
if [[ "${PHPSelect}" =~ ^[123]$ ]]; then
    PhpMyAdmin_Ver='phpMyAdmin-4.0.10.20-all-languages'
elif [[ "${PHPSelect}" =~ ^[456]$ ]]; then
    PhpMyAdmin_Ver='phpMyAdmin-4.9.11-all-languages'
else
    PhpMyAdmin_Ver='phpMyAdmin-5.2.3-all-languages'
fi
APR_Ver='apr-1.7.6'
APR_Util_Ver='apr-util-1.6.6'
if [ "${ApacheSelect}" = "1" ]; then
    Apache_Ver='httpd-2.2.34'
elif [ "${ApacheSelect}" = "2" ]; then
    Apache_Ver='httpd-2.4.72'
fi

Pureftpd_Ver='pure-ftpd-1.0.55'

XCache_Ver='xcache-3.2.0'
ImageMagick_Ver='ImageMagick-7.1.2-38'
Imagick_Ver='imagick-3.8.1'
ZendOpcache_Ver='zendopcache-7.0.5'
Redis_Stable_Ver='redis-8.12.2'
PHPRedis_Ver='redis-6.4.0'
Memcached_Ver='memcached-1.6.47'
Libmemcached_Ver='libmemcached-1.0.18'
PHPMemcached_Ver='memcached-2.2.0'
PHP7Memcached_Ver='memcached-3.1.5'
PHP8Memcached_Ver='memcached-3.4.0'
PHPMemcache_Ver='memcache-3.0.8'
PHP7Memcache_Ver='memcache-4.0.5.2'
PHP8Memcache_Ver='memcache-8.2'
PHPOldApcu_Ver='apcu-4.0.11'
PHPNewApcu_Ver='apcu-5.2.0'
PHPApcu_Bc_Ver='apcu_bc-1.0.5'
PHPSodium_Ver='libsodium-2.0.23'
PHPSwoole_Ver='swoole-6.3.2'
