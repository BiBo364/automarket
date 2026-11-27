#!/bin/sh
# Time zone tables for Groupdate (charts grouped by day/week in Asia/Ho_Chi_Minh). Runs on a fresh volume.
mysql_tzinfo_to_sql /usr/share/zoneinfo | mysql -uroot -p"$MYSQL_ROOT_PASSWORD" mysql
