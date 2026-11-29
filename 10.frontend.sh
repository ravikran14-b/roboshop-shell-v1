#!/bin/bash

user_id=$(id -u)
logs_folder="/var/log/shell-practice"
logs_file="${logs_folder}/$0.log"
domain_name=ravi-devops.space
scripts_dir=$( dirname "$(realpath "$0")")



if [ $user_id -ne 0 ]; then
     echo "Please run the script with sudo accesss"
     exit 1
fi

mkdir -p $logs_folder

timestamp() {
    date +"%F %T"
}

validate(){
    if [ $1 -ne 0 ]; then
       echo "$(timestamp) [ERROR] $2....FAILED" | tee -a $logs_file
       exit 1
else 
   echo "$(timestamp) [INFO] $2... SUCCESS" | tee -a $logs_file
fi
}

echo "$(timestamp) [INFO] ==== Script started Execution ====" | tee -a $logs_file

dnf module disable nginx -y  &>> $logs_file
dnf module enable nginx:1.26 -y  &>> $logs_file
dnf install nginx -y  &>> $logs_file
validate $? "Installing Nginx"

systemctl enable nginx  &>> $logs_file
systemctl start nginx   &>> $logs_file
validate $? "Starting Nginx Service"

#adding this because if we run second time the code should not stuck and say files already exists (IDEMPOTENCY)
rm -rf /usr/share/nginx/html/* &>> $logs_file
validate $? "removing default html file"


curl -L -o /tmp/frontend.zip https://raw.githubusercontent.com/daws-92s/roboshop-documentation/refs/heads/main/artifacts/frontend-v4.zip
cd /usr/share/nginx/html
unzip /tmp/frontend.zip
validate $? "Downloadting frontend content"


script_name=$0

sed -i "s/DOMAIN_NAME/$domain_name/g" "$scripts_dir/roboshop.conf" &>> $logs_file
cp "$scripts_dir/roboshop.conf" /etc/nginx/default.d/roboshop.conf &>> $logs_file
validate $? "Copied roboshop config"


nginx -t   &>> $logs_file
validate $? "Nginx syntax"

systemctl restart nginx  &>> $logs_file
systemctl status nginx  
validate $? "restarting nginx service"

curl http://localhost/health
curl http://localhost/api/catalogue/health
validate $? "health check"

echo "$(timestamp) [INFO] Script completed in $SECONDS seconds"
echo "$(timestamp) [INFO] ==== Script complated Execution ====" | tee -a $logs_file