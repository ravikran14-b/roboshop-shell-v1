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

dnf module enable maven:3.9 -y &>> $logs_file
dnf install maven java-25-openjdk-devel -y &>> $logs_file
validate $? "Installing java and maven"



echo "$(timestamp) [INFO] Script completed in $SECONDS seconds"
echo "$(timestamp) [INFO] ==== Script complated Execution ====" | tee -a $logs_file