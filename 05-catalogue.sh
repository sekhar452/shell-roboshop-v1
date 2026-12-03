#!/bin/bash

logs_folder="var/log/roboshop"

logs_file=${logs_folder}/${0}.log
scripts_dir=$(dirname "$(realpath "$0")")
DOMAIN_NAME="sekhardaws92.store"
R="\e[31m"
G="\e[32m"
Y="\e[33m"
N="\e[0m"


user_id=$(id -u)

if [ $user_id -ne 0 ];then
    
    echo "Please run the script the using the sudo access"

    exit 1

fi

mkdir -p $logs_folder

echo "Script started execution at $(date +"%F %T")" | tee -a $logs_file



validate(){

    if [ $1 -ne 0 ];then
        
        echo -e "$(timestamp) [ERROR] ${2}..${R}FAILED${N}" | tee -a $logs_file
        
        exit 1
    else
        echo -e "$(timestamp) [INFO] ${2}..${G}SUCCESS${N}" | tee -a $logs_file
    fi
}

timestamp(){

    date "+%F %T"
}

echo "$(timestamp) [INFO] ==== Script started Exection ============" | tee -a $logs_file

dnf module disable nodejs -y &>> $logs_file
dnf module enable nodejs:24 -y &>> $logs_file
dnf install nodejs -y & >> $logs_file
validate $? "Installing the node js version 24"


id roboshop &>> $logs_file
if [ $? -ne 0 ]; then
    useradd --system --home /app --shell /sbin/nologin --comment "roboshop system user" roboshop &>> $logs_file
    validate $? "Creating roboshop system user"
else
    echo -e "System user roboshop already exists ... $Y SKIPPING $N" &>> $logs_file
fi

rm -rf /app
validate $? "Removing old code"

mkdir -p /app &>> $logs_file
validate $? "Making application directory"


curl -L -o /tmp/catalogue.zip https://raw.githubusercontent.com/daws-92s/roboshop-documentation/refs/heads/main/artifacts/catalogue-v4.zip &>> $logs_file
validate $? "downloding application"

cd /app
unzip /tmp/catalogue.zip &>> $logs_file
validate $? "unzipping the catalogue"

npm install &>> $logs_file
validate $? "Installing dependencies"



cp "$scripts_dir/catalogue.service" /etc/systemd/system/catalogue.service &>> $logs_file
validate $? "Copied the catalogue service to service file"

systemctl daemon-reload &>> $logs_file
systemctl enable catalogue &>> $logs_file
systemctl start catalogue &>> $logs_file
validate $? "enabling and starting catalogue"


cp "$scripts_dir/mongo.repo" /etc/yum.repos.d/mongo.repo
validate $? "Adding Mongo repo"

dnf install mongodb-mongosh -y &>> $logs_file
validate $? "Installing MongoDB Client"


product_count=$(mongosh --host "mongodb.$domain_name" --quiet --eval 'db.getSiblingDB("catalogue").products.countDocuments()' 2>> $logs_file)
validate $? "Connecting to MongoDB"

if [ "$product_count" -eq 0 ]; then
    mongosh --host "mongodb.$domain_name" </app/db/master-data.js &>> $logs_file
    validate $? "Loading products"
else
    echo -e "$(timestamp) [INFO] Products are already loaded...${Y}SKIPPING${N}"
fi

systemctl restart catalogue
validate $? "Restarting Catalogue"

echo "$(timestamp) [INFO] Script completed in $SECONDS seconds"
echo "$(timestamp) [INFO] ==== Script ended Exection ============" | tee -a $logs_file