#!/bin/bash

# رنگ‌ها برای خروجی
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo -e "${GREEN}========================================${NC}"
echo -e "${GREEN}شروع نصب کامل LEMP Stack روی سرور${NC}"
echo -e "${GREEN}========================================${NC}"

# 1. تنظیم میرور روی آروان کلاد
echo -e "${YELLOW}مرحله 1: تنظیم میرور آروان کلاد...${NC}"
sudo sed -i 's|http://archive.ubuntu.com|http://mirror.arvancloud.ir/ubuntu|g' /etc/apt/sources.list
sudo sed -i 's|http://security.ubuntu.com|http://mirror.arvancloud.ir/ubuntu|g' /etc/apt/sources.list
sudo apt update
echo -e "${GREEN}میرور آروان کلاد با موفقیت تنظیم شد${NC}"

# 2. نصب Nginx
echo -e "${YELLOW}مرحله 2: نصب Nginx...${NC}"
sudo apt install -y nginx
sudo systemctl start nginx
sudo systemctl enable nginx
echo -e "${GREEN}Nginx با موفقیت نصب شد${NC}"

# 3. اضافه کردن مخزن PHP 8.3
echo -e "${YELLOW}مرحله 3: اضافه کردن مخزن PHP 8.3...${NC}"
sudo apt install -y software-properties-common
sudo add-apt-repository ppa:ondrej/php -y
sudo apt update
echo -e "${GREEN}مخزن PHP 8.3 اضافه شد${NC}"

# 4. نصب PHP 8.3 و اکستنشن‌ها
echo -e "${YELLOW}مرحله 4: نصب PHP 8.3 و اکستنشن‌های مورد نیاز...${NC}"
sudo apt install -y php8.3-fpm php8.3-cli php8.3-mysql php8.3-mbstring php8.3-xml php8.3-curl php8.3-zip php8.3-gd php8.3-bcmath php8.3-intl php8.3-soap
sudo systemctl start php8.3-fpm
sudo systemctl enable php8.3-fpm
echo -e "${GREEN}PHP 8.3 با موفقیت نصب شد${NC}"

# 5. تنظیم php.ini برای آپلود فایل
echo -e "${YELLOW}مرحله 5: تنظیم php.ini...${NC}"
sudo sed -i 's/memory_limit = .*/memory_limit = 512M/' /etc/php/8.3/fpm/php.ini
sudo sed -i 's/upload_max_filesize = .*/upload_max_filesize = 100M/' /etc/php/8.3/fpm/php.ini
sudo sed -i 's/post_max_size = .*/post_max_size = 100M/' /etc/php/8.3/fpm/php.ini
sudo sed -i 's/max_execution_time = .*/max_execution_time = 300/' /etc/php/8.3/fpm/php.ini
sudo sed -i 's/max_input_time = .*/max_input_time = 300/' /etc/php/8.3/fpm/php.ini
echo -e "${GREEN}تنظیمات php.ini اعمال شد${NC}"

# 6. نصب MySQL Server
echo -e "${YELLOW}مرحله 6: نصب MySQL Server...${NC}"
sudo apt install -y mysql-server
sudo systemctl start mysql
sudo systemctl enable mysql
echo -e "${GREEN}MySQL با موفقیت نصب شد${NC}"

# 7. نصب phpMyAdmin
echo -e "${YELLOW}مرحله 7: نصب phpMyAdmin...${NC}"
sudo apt install -y phpmyadmin
echo -e "${GREEN}phpMyAdmin با موفقیت نصب شد${NC}"

# 8. تنظیم Nginx برای phpMyAdmin روی پورت 7090
echo -e "${YELLOW}مرحله 8: تنظیم Nginx برای phpMyAdmin روی پورت 7090...${NC}"
sudo tee /etc/nginx/sites-available/phpmyadmin << 'EOF'
server {
    listen 7090;
    server_name _;
    
    root /usr/share/phpmyadmin;
    index index.php index.html index.htm;
    
    location / {
        try_files $uri $uri/ =404;
    }
    
    location ~ \.php$ {
        include snippets/fastcgi-php.conf;
        fastcgi_pass unix:/var/run/php/php8.3-fpm.sock;
        fastcgi_param SCRIPT_FILENAME $document_root$fastcgi_script_name;
        include fastcgi_params;
    }
}
EOF

sudo ln -s /etc/nginx/sites-available/phpmyadmin /etc/nginx/sites-enabled/
sudo nginx -t
sudo systemctl restart nginx
echo -e "${GREEN}phpMyAdmin روی پورت 7090 تنظیم شد${NC}"

# 9. تنظیم رمز root برای MySQL
echo -e "${YELLOW}مرحله 9: تنظیم رمز root برای MySQL...${NC}"
MYSQL_PASSWORD="bYCur{4j5ks"
sudo mysql -e "ALTER USER 'root'@'localhost' IDENTIFIED WITH mysql_native_password BY '${MYSQL_PASSWORD}';"
sudo mysql -e "FLUSH PRIVILEGES;"
echo -e "${GREEN}رمز root MySQL تنظیم شد: ${MYSQL_PASSWORD}${NC}"

# 10. ایجاد دیتابیس‌ها و یوزرها
echo -e "${YELLOW}مرحله 10: ایجاد دیتابیس‌ها و یوزرها...${NC}"

# دیتابیس bpms
sudo mysql -u root -p${MYSQL_PASSWORD} -e "CREATE DATABASE IF NOT EXISTS bpms_db;"
sudo mysql -u root -p${MYSQL_PASSWORD} -e "CREATE USER IF NOT EXISTS 'bpms_user'@'localhost' IDENTIFIED BY '${MYSQL_PASSWORD}';"
sudo mysql -u root -p${MYSQL_PASSWORD} -e "GRANT ALL PRIVILEGES ON bpms_db.* TO 'bpms_user'@'localhost';"

# دیتابیس ticket
sudo mysql -u root -p${MYSQL_PASSWORD} -e "CREATE DATABASE IF NOT EXISTS ticket_db;"
sudo mysql -u root -p${MYSQL_PASSWORD} -e "CREATE USER IF NOT EXISTS 'ticket_user'@'localhost' IDENTIFIED BY '${MYSQL_PASSWORD}';"
sudo mysql -u root -p${MYSQL_PASSWORD} -e "GRANT ALL PRIVILEGES ON ticket_db.* TO 'ticket_user'@'localhost';"

# دیتابیس cms
sudo mysql -u root -p${MYSQL_PASSWORD} -e "CREATE DATABASE IF NOT EXISTS cms_db;"
sudo mysql -u root -p${MYSQL_PASSWORD} -e "CREATE USER IF NOT EXISTS 'cms_user'@'localhost' IDENTIFIED BY '${MYSQL_PASSWORD}';"
sudo mysql -u root -p${MYSQL_PASSWORD} -e "GRANT ALL PRIVILEGES ON cms_db.* TO 'cms_user'@'localhost';"

sudo mysql -u root -p${MYSQL_PASSWORD} -e "FLUSH PRIVILEGES;"
echo -e "${GREEN}دیتابیس‌ها و یوزرها با موفقیت ایجاد شدند:${NC}"
echo -e "${GREEN}  - bpms_db / bpms_user${NC}"
echo -e "${GREEN}  - ticket_db / ticket_user${NC}"
echo -e "${GREEN}  - cms_db / cms_user${NC}"
echo -e "${GREEN}  - رمز همه یوزرها: ${MYSQL_PASSWORD}${NC}"

# 11. نصب Composer (اختیاری)
echo -e "${YELLOW}مرحله 11: نصب Composer...${NC}"
curl -sS https://getcomposer.org/installer | php
sudo mv composer.phar /usr/local/bin/composer
echo -e "${GREEN}Composer با موفقیت نصب شد${NC}"

# 12. تنظیم دسترسی‌ها
echo -e "${YELLOW}مرحله 12: تنظیم دسترسی‌های پوشه‌ها...${NC}"
sudo mkdir -p /var/lib/php/upload_temp
sudo chown -R www-data:www-data /var/lib/php/upload_temp
sudo chmod -R 755 /var/lib/php/upload_temp
echo -e "${GREEN}دسترسی‌ها تنظیم شدند${NC}"

# 13. ریستارت نهایی سرویس‌ها
echo -e "${YELLOW}مرحله 13: ریستارت نهایی سرویس‌ها...${NC}"
sudo systemctl restart nginx
sudo systemctl restart php8.3-fpm
sudo systemctl restart mysql

# 14. تنظیم PHP CLI به نسخه 8.3
echo -e "${YELLOW}مرحله 14: تنظیم PHP CLI به نسخه 8.3...${NC}"
sudo update-alternatives --set php /usr/bin/php8.3
echo -e "${GREEN}PHP CLI به نسخه 8.3 تغییر کرد${NC}"

# 15. نمایش اطلاعات نهایی
echo -e "${GREEN}========================================${NC}"
echo -e "${GREEN}نصب با موفقیت کامل شد!${NC}"
echo -e "${GREEN}========================================${NC}"
echo -e "${GREEN}اطلاعات نصب:${NC}"
echo -e "${YELLOW}Nginx:${NC} http://172.17.3.15"
echo -e "${YELLOW}phpMyAdmin:${NC} http://172.17.3.15:7090"
echo -e "${YELLOW}MySQL Root Password:${NC} ${MYSQL_PASSWORD}"
echo -e "${YELLOW}PHP Version:${NC} $(php -v | head -1)"
echo -e "${YELLOW}MySQL Version:${NC} $(mysql --version)"
echo -e "${YELLOW}Nginx Version:${NC} $(nginx -v 2>&1)"
echo -e "${GREEN}========================================${NC}"
echo -e "${GREEN}دیتابیس‌های ایجاد شده:${NC}"
echo -e "  - bpms_db (user: bpms_user)"
echo -e "  - ticket_db (user: ticket_user)"
echo -e "  - cms_db (user: cms_user)"
echo -e "${GREEN}========================================${NC}"