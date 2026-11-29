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

dnf install python3.14 python3.14-pip -y  &>> $logs_file
python3.14 --version  &>> $logs_file
validate $? "Installing Python"


id roboshop
if [ $? -ne 0 ]; then
useradd --system --home /app --shell /sbin/nologin --comment "roboshop system user" roboshop
validate $? "Creating system user"

else
echo "$(timestamp) [INFO] ==== User already exists... SKIPPING ====" | tee -a $logs_file

fi

#adding this because if we run second time the code should not stuck and say files already exists (IDEMPOTENCY)
rm -rf /app  &>> $logs_file
rm -f /tmp/payment.zip &>> $logs_file
validate $? "removing old code if exists"


mkdir -p /app # -p Prevents errors if the directory already exists (idempotency)
validate $? "Creating app directory"

curl -L -o /tmp/payment.zip https://raw.githubusercontent.com/daws-92s/roboshop-documentation/refs/heads/main/artifacts/payment-v4.zip
validate $? "Downloadting payment"

cd /app
unzip /tmp/payment.zip
validate $? "Unzipping"

python3.14 -m venv /app/.venv &>> $logs_file
validate $? "Creating virtual environment"

/app/.venv/bin/pip install -r requirements.txt &>> $logs_file
validate $? "Installing dependencies"

script_name=$0

sed -i "s/DOMAIN_NAME/$domain_name/g" "$scripts_dir/payment.service" &>> $logs_file
cp "$scripts_dir/payment.service" /etc/systemd/system/payment.service &>> $logs_file

systemctl daemon-reload
systemctl enable payment
systemctl start payment
validate "Starting payment service"

echo "$(timestamp) [INFO] Script completed in $SECONDS seconds"
echo "$(timestamp) [INFO] ==== Script complated Execution ====" | tee -a $logs_file