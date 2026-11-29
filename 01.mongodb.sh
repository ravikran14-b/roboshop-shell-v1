#!/bin/bash

user_id=$(id -u)
logs_folder="/var/log/shell-practice"
logs_file="${logs_folder}/$0.log"


if [ $user_id -ne 0 ]; then
     echo "Please run the script with sudo accesss"
     exit 1
fi

mkdir -p $logs_folder

echo "script started executing at $(date +"%F %T")"

validate(){
    if [ $1 -ne 0 ]; then
       echo "$2....FAILED" | tee -a $logs_file
       exit 1
else 
   echo "$2... SUCCESS" | tee -a $logs_file
fi
}

cp mongo.repo /etc/yum.repos.d/mongo.repo
validate $? "Adding mongo repo"

dnf install mongodb-org -y &>> $logs_file
validate $? "installing mongodb"

systemctl enable mongod &>> $logs_file
systemctl start mongod &>> $logs_file
validate $? "enabling and starting mongod service"

sed -i 's/127.0.0.1/0.0.0.0/' /etc/mongod.conf #recheck if the IPs changed to 0.0.0.0 otherwise other servers wont reach out to mongodb
validate $? "Updating remote connections to mongoDB"

systemctl restart mongod
validate $? "restarting mongodb service"

