#! /bin/bash
# Programming and idea by : Iman Homayouni
# GitLab : http://gitlab.homayouni.info/
# Email : iman@homayouni.info
# Last update : Thu, 10 Jul 2025 18:43:58
# zabbix-installer v1.0.1 [main branch]
# ------------------------------------------------------------------------------------------------------------------------------------- #
php_timezone="Asia/Tehran"
zbx_first_package='http://mirror.homayouni.info/zabbix/7.0/pool/main/z/zabbix-release/zabbix-release_latest_7.0%2Bubuntu24.04_all.deb'
zbx_repo='http://mirror.homayouni.info/zabbix/7.0/'
psql_repo='http://mirror.homayouni.info/postgresql/'
timescaledb_gpg='http://mirror.homayouni.info/timescaledb/gpgkey'
timescaledb_repo='http://mirror.homayouni.info/timescaledb/mirror/packagecloud.io/timescale/timescaledb/ubuntu/'
# ------------------------------------------------------------------------------------------------------------------------------------- #

# orig dir
orig_dir=$(pwd)

# change directory to temp
cd /tmp/

# download check-root-privilege project
git -c http.sslVerify=false clone https://gitlab.homayouni.info/homayouni/check-root-privilege -b main

# run check-root-privilege script
bash /tmp/check-root-privilege/check-root-privilege.sh &> /dev/null
[ "$?" != "0" ] && echo 'Permission denied. use root user' && exit 1

# download find-os-version project
git -c http.sslVerify=false clone https://gitlab.homayouni.info/homayouni/find-os-version -b main

# run find-os-version script
bash /tmp/find-os-version/find-os-version.sh | grep -i 'noble' &> /dev/null
[ "$?" != "0" ] && echo 'Only noble distribution [Linux Ubuntu 24.04] supported' && exit 1

# move to orig dir
cd "$orig_dir"

# print questions on terminal
echo -en "[>] Enter database username : " ; read database_username
echo -en "[>] Enter database name     : " ; read database_name
echo -en "[>] Enter database password : " ; read database_password

# check variables
[ -z "$database_username" ] && database_username='zabbix'
[ -z "$database_name"     ] && database_name='zabbix'
[ -z "$database_password" ] && database_password='zabbix'


function check {
    # check package installation
    output=$(apt policy $1 2> /dev/null | grep Installed | cut -d ':' -f 2)
    if [ -z "$output" ] ; then
        # no installation
        return 1
    else
        # installation
        return 0
    fi
}


function configure-zabbix {
    # Create user for postgresql in system [/etc/passwd]
    [ "$database_username" != "zabbix" ] && adduser --quiet \
    --system --disabled-login --ingroup zabbix \
    --home /var/lib/zabbix/ --no-create-home $database_username

    # Create user for postgresql and set password for user
    sudo -u postgres psql -c "create role $database_username with login password '$database_password';"

    # Create database in postgresql
    sudo -u postgres createdb -O $database_username $database_name 2> /dev/null

    # Import zabbix schema to database
    zcat /usr/share/zabbix-sql-scripts/postgresql/server.sql.gz | sudo -u $database_username psql $database_name

    # Change timezone for php
    city=$(echo -e "$php_timezone" | cut -d '/' -f 2)
    state=$(echo -e "$php_timezone" | cut -d '/' -f 1)
    sed -i "s/Riga/$city/g" /etc/zabbix/apache.conf && sed -i "s/Europe/$state/g" /etc/zabbix/apache.conf && sed -i "s/# php_value/php_value/g" /etc/zabbix/apache.conf

    # Convert all 'DBName' & 'DBUser' & 'DBPassword' to comment
    sed -i 's/.*DBName=/#&/' /etc/zabbix/zabbix_server.conf
    sed -i 's/.*DBUser=/#&/' /etc/zabbix/zabbix_server.conf
    sed -i 's/.*DBPassword=/#&/' /etc/zabbix/zabbix_server.conf

    # Add 'DBName' & 'DBUser' & 'DBPassword' to config file
    echo -e "DBName=$database_name" >> /etc/zabbix/zabbix_server.conf

    # Add 'DBName' & 'DBUser' & 'DBPassword' to config file
    echo -e "DBUser=$database_username" >> /etc/zabbix/zabbix_server.conf

    # Add 'DBName' & 'DBUser' & 'DBPassword' to config file
    echo -e "DBPassword=$database_password" >> /etc/zabbix/zabbix_server.conf

    # change php_value memory_limit size in /etc/zabbix/apache.conf
    sed -i 's/php_value memory_limit 128M/php_value memory_limit 1024M/g' /etc/zabbix/apache.conf

    # change php_value post_max_size size in /etc/zabbix/apache.conf
    sed -i 's/php_value post_max_size 16M/php_value post_max_size 1024M/g' /etc/zabbix/apache.conf

    # change php_value upload_max_filesize size in /etc/zabbix/apache.conf 
    sed -i 's/php_value upload_max_filesize 2M/php_value upload_max_filesize 1024M/g' /etc/zabbix/apache.conf

    # change CacheSize in /etc/zabbix/zabbix_server.conf
    sed -i 's/# CacheSize=8M/CacheSize=1024M/g' /etc/zabbix/zabbix_server.conf

    # change upload_max_filesize in /etc/php/8.*/apache2/php.ini
    sed -i 's/upload_max_filesize = 2M/upload_max_filesize = 1024M/g' /etc/php/8.*/apache2/php.ini
}


# install some packages
apt-get update
apt-get install -y tmux htop git p7zip-full net-tools

# check package installation
check tmux || exit 1
check htop || exit 1
check git || exit 1
check p7zip-full || exit 1

# remove zabbix-release_latest_7.0+ubuntu24.04_all.deb old files
rm -rf zabbix-release_latest_7.0+ubuntu24.04_all.deb &> /dev/null

# download zabbix package
wget "$zbx_first_package"

# install zabbix package
apt install -y ./zabbix-release_latest_7.0+ubuntu24.04_all.deb

# remove zabbix-release_latest_7.0+ubuntu24.04_all.deb old files
rm -rf zabbix-release_latest_7.0+ubuntu24.04_all.deb &> /dev/null

rm -rf /etc/apt/sources.list.d/zabbix-tools.list

# change zabbix repo
echo "deb [arch=amd64] $zbx_repo noble main" > /etc/apt/sources.list.d/zabbix.list

# update packages header
apt-get update

# install postgresql-common packages
apt-get install -y postgresql-common

# check package installation
check postgresql-common || exit 1

# check package installation
check postgresql-common || exit 1

# change postgresql repo
cat << EoF > /etc/apt/sources.list.d/pgdg.sources
Types: deb
Architectures: amd64
URIs: $psql_repo
Suites: noble-pgdg
Components: main
Signed-By: /usr/share/postgresql-common/pgdg/apt.postgresql.org.gpg
EoF

# update packages header
apt-get update

# remove timescaledb key
rm -rf gpgkey &> /dev/null

# download timescaledb key
wget "$timescaledb_gpg"

# install timescaledb key
cat gpgkey | gpg --dearmor -o /etc/apt/trusted.gpg.d/timescaledb.gpg --yes

# remove timescaledb key
rm -rf gpgkey &> /dev/null

# change timescaledb key
echo -e "deb [arch=amd64] $timescaledb_repo noble main" > /etc/apt/sources.list.d/timescaledb.list

# update packages header
apt-get update

# install timescaledb packages
apt-get install -y timescaledb-2-postgresql-16

# check package installation
check timescaledb-2-postgresql-16 || exit 1

# check package installation
check timescaledb-2-postgresql-16 || exit 1

# create backup from postgresql.conf
cp /etc/postgresql/16/main/postgresql.conf /etc/postgresql/16/main/.postgresql.conf.orig

echo "listen_addresses='*'" >> /etc/postgresql/16/main/postgresql.conf
echo "shared_preload_libraries = 'timescaledb'" >> /etc/postgresql/16/main/postgresql.conf

# restart postgresql service
systemctl restart postgresql

# cleanup terminal
reset

# print postgresql listing port
netstat -puntl | grep 5432

# wait 5 sec
sleep 5

# install some zabbix packages
apt-get install -y zabbix-server-pgsql zabbix-frontend-php php8.3-pgsql zabbix-apache-conf zabbix-sql-scripts zabbix-agent

# check package installation
check zabbix-server-pgsql || exit 1
check zabbix-frontend-php || exit 1
check php8.3-pgsql || exit 1
check zabbix-apache-conf || exit 1
check zabbix-sql-scripts || exit 1
check zabbix-agent || exit 1

# run configure-zabbix function
configure-zabbix

# restart zabbix service
systemctl restart zabbix-server zabbix-agent apache2
systemctl enable zabbix-server zabbix-agent apache2

# copy custom html dir to system
rm -rf /var/www/html/
cp -ra html /var/www/
chown -R www-data:www-data /var/www/html/
chmod -R 755 /var/www/html/

# cleanup terminal
reset

echo -e "[>] --------------------------------------------------------------------------------------- [<]"
echo -e "[>] Zabbix database_username : $database_username"
echo -e "[>] Zabbix database_name     : $database_name"
echo -e "[>] Zabbix database_password : $database_password"
echo -e "[>] The default URL for Zabbix UI when using Apache web server is http://0.0.0.0/zabbix"
echo -e "[>] --------------------------------------------------------------------------------------- [<]"