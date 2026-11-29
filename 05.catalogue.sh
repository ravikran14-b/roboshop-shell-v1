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

dnf module disable nodejs -y &>> $logs_file
dnf module enable nodejs:24 -y &>> $logs_file
dnf install nodejs -y &>> $logs_file
validate $? "Installing nodejs"

id roboshop
if [ $? -ne 0 ]; then
useradd --system --home /app --shell /sbin/nologin --comment "roboshop system user" roboshop
validate $? "Creating system user"

else
echo "$(timestamp) [INFO] ==== User already exists... SKIPPING ====" | tee -a $logs_file

fi

#adding this because if we run second time the code should not stuck and say files already exists (IDEMPOTENCY)
rm -rf /app  &>> $logs_file
rm /tmp/catalogue.zip &>> $logs_file
validate $? "removing old code if exists"


mkdir -p /app # -p Prevents errors if the directory already exists (idempotency)
validate $? "Creating app directory"

curl -L -o /tmp/catalogue.zip https://raw.githubusercontent.com/daws-92s/roboshop-documentation/refs/heads/main/artifacts/catalogue-v4.zip
validate $? "Downloadting catalogue"

cd /app
unzip /tmp/catalogue.zip
validate $? "Unzipping"

npm install &>> $logs_file
validate $? "Installing dependencies"

script_name=$0

sed -i "s/DOMAIN_NAME/$domain_name/g" "$scripts_dir/catalogue.service" &>> $logs_file
cp "$scripts_dir/catalogue.service" /etc/systemd/system/catalogue.service &>> $logs_file

systemctl daemon-reload &>> $logs_file
systemctl enable catalogue &>> $logs_file
systemctl start catalogue &>> $logs_file
validate $? "Starting and enabling catalogue service"


cp "$scripts_dir/mongo.repo" /etc/yum.repos.d/mongo.repo &>> $logs_file
validate $? "Adding Mongo repo"

dnf install mongodb-mongosh -y &>> $logs_file
validate $? "installing mongodb client"

Product_count=$(mongosh --host mongodb.$domain_name --quiet --eval 'db.getSiblingDB("catalogue").products.countDocuments()')
validate $? "Connecting to Mongodb"

if [ $product_count = 0 ]; then

mongosh --host "mongodb.$domain_name" </app/db/master-data.js
validate $? "loading products"

else

echo "$(timestamp) [INFO] ==== Products are already loaded.. SKIPPING ====" | tee -a $logs_file

fi

systemctl restart catalogue &>> $logs_file
validate $? "restarting catalogue service"

systemctl status catalogue
journalctl -u catalogue -f
curl http://localhost:8080/health
curl http://localhost:8080/products

echo "$(timestamp) [INFO] Script completed in $SECONDS seconds"
echo "$(timestamp) [INFO] ==== Script complated Execution ====" | tee -a $logs_file