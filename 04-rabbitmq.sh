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

cp rabbitmq.repo /etc/yum.repos.d/rabbitmq.repo
validate $? "Adding RabbitMq Repo"

dnf install erlang rabbitmq-server -y &>> logs_file
validate $? "Installing Rabbit Mq Server"

systemctl enable rabbitmq-server &>> logs_file
systemctl start rabbitmq-server &>> logs_file
validate $? "Starting and Enabling RabbitMq Server"


rabbitmqctl list_users | grep -qw roboshop
validate $? "checking the user is already present or not if not it will create other wise it will ignore"


rabbitmqctl add_user roboshop roboshop123 &>> logs_file
validate $? "Creating RabbitMq user for Roboshop"



rabbitmqctl set_permissions -p / roboshop ".*" ".*" ".*" &>> logs_file
validate $? "Setting Persmissions for  RabbitMq user for Roboshop"

echo "$(timestamp) [INFO] Script completed in $SECONDS seconds"
echo "$(timestamp) [INFO] ==== Script ended Exection ============" | tee -a $logs_file

