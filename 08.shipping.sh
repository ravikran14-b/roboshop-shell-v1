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

# Now we need to select the java version this is manual script= alternatives --config java
# We have to give= alternatives --set java /usr/lib/jvm/java-25-openjdk/bin/java
# to check version= java --version


alternatives --set java "/usr/lib/jvm/java-25-openjdk/bin/java"
validate $? "Setting Java25 as default Java version"

echo "export JAVA_HOME=$(dirname $(dirname $(readlink -f /usr/bin/java)))" > /etc/profile.d/java.sh
source /etc/profile.d/java.sh
echo $JAVA_HOME
validate $? "Setting JAVA home under maven"

id roboshop
if [ $? -ne 0 ]; then
useradd --system --home /app --shell /sbin/nologin --comment "roboshop system user" roboshop
validate $? "Creating system user"

else
echo "$(timestamp) [INFO] ==== User already exists... SKIPPING ====" | tee -a $logs_file

fi

#adding this because if we run second time the code should not stuck and say files already exists (IDEMPOTENCY)
rm -rf /app  &>> $logs_file
rm -f /tmp/shipping.zip &>> $logs_file
validate $? "removing old code if exists"


mkdir -p /app # -p Prevents errors if the directory already exists (idempotency)
validate $? "Creating app directory"

curl -L -o /tmp/shipping.zip https://raw.githubusercontent.com/daws-92s/roboshop-documentation/refs/heads/main/artifacts/shipping-v4.zip
validate $? "Downloadting cart"

cd /app
unzip /tmp/shipping.zip
validate $? "Unzipping"

mvn clean package &>> $logs_file
validate $? "Installing dependencies"

mv target/shipping.jar shipping.jar &>> $logs_file
validate $? "Moving shipping.jar file"

script_name=$0

sed -i "s/DOMAIN_NAME/$domain_name/g" "$scripts_dir/shipping.service" &>> $logs_file
cp "$scripts_dir/shipping.service" /etc/systemd/system/shipping.service &>> $logs_file

dnf install mysql -y &>> $logs_file
validate $? "Installing my SQL client"

count=$(mysql -h mysql.ravi-devops.space -u root -pRoboShop@1 -N -B -e "SELECT COUNT(*) AS total_rows FROM cities.cities;")

#Use -z "$var" in an if‑statement to check whether a shell variable is empty
# || - 'or'

if [ -z "$count" ] || [ $count = 0 ]; then

mysql -h mysql.$domain_name -uroot -pRoboShop@1 < /app/db/master-data.sql &>> $logs_file
validate $? "loading shipping data"

else 
    echo -e "$(timestamp) [INFO] Master Data already loaded.... SKIPPING"

fi
# to verify  mysql record count in table
# mysql -h mysql.ravi-ravi-devops.space -u root -pRoboShop@1 -e "SELECT COUNT(*) AS total_rows FROM cities.cities;"

mysql -h "mysql.$domain_name" -uroot -pRoboShop@1 < /app/db/app-user.sql
validate $? "Creating app user"

systemctl daemon-reload &>> $logs_file
systemctl enable shipping &>> $logs_file
systemctl start shipping &>> $logs_file
validate $? "Starting and enabling shipping service"

systemctl status shipping &>> $logs_file
systemctl restart shipping &>> $logs_file
validate $? "restarting/ Starting user service"

echo "$(timestamp) [INFO] Script completed in $SECONDS seconds"
echo "$(timestamp) [INFO] ==== Script complated Execution ====" | tee -a $logs_file