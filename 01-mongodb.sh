#!/bin/bash

logs_folder="var/log/roboshop"

logs_file=${logs_folder}/${0}.log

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
        
        echo -e "${2}..${R}FAILED${N}" | tee -a $logs_file
        
        exit 1
    else
        echo -e "${2}..${G}SUCCESS${N}" | tee -a $logs_file
    fi
}


cp mongo.repo /etc/yum.repos.d/mongo.repo

validate $? "Adding mongo repo"

dnf install mongodb-org -y &>> logs_file
validate $? "Install Mongodb"

systemctl enable mongod  &>> logs_file
systemctl start mongod  &>> logs_file
validate $? "Enable and start MongoDB"


sed -i 's/127.0.0.1/0.0.0.0/g' /etc/mongo.d.conf
validate $? "updating remote connections to MongodB"

systemctl restart mongod
validate $? "Restarting mongodb"




