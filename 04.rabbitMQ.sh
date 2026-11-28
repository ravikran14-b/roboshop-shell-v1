#!/bin/bash

user_id=$(id -u)
logs_folder="/var/log/shell-practice"
logs_file="${logs_folder}/$0.log"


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

cp rabbitmq.repo /etc/yum.repos.d/rabbitmq.repo &>> $logs_file
validate $? "copying rebbitmq repo"

dnf install erlang rabbitmq-server -y &>> $logs_file
validate $? "installing rabbitmq"

systemctl enable rabbitmq-server &>> $logs_file
systemctl start rabbitmq-server &>> $logs_file
validate $? "installing rabbitmq service"

# idempotency - script should verify if the user already exists or not if not  proceed creating new one

rabbitmqctl list_users | grep -qw "roboshop"
if [ $? -ne 0 ]; then

rabbitmqctl add_user roboshop roboshop123 &>> $logs_file
validate $? "Creating RabbitMQ user for Roboshop"
 
 else 
 echo "$(timestamp) [INFO] ==== User already exists...SKIPPING ====" | tee -a $logs_file


 fi

rabbitmqctl set_permissions -p / roboshop ".*" ".*" ".*" &>> $logs_file
validate $? "Setting permissions for rabbitMQ"


echo "$(timestamp) [INFO] Script completed in $SECONDS seconds" 
echo "$(timestamp) [INFO] ==== Script complated Execution ====" | tee -a $logs_file