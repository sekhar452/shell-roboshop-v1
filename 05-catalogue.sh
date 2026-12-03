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

dnf module disable nodejs -y & >> $logs_file
dnf module enable nodejs:24 -y & >> $logs_file
dnf install nodejs -y & >> $logs_file
validate $? "Installing the node js version 24"


id roboshop & >> $logs_file

if [ $? -ne 0 ]; then
    useradd --system --home /app --shell /sbin/nologin --comment "roboshop system user" roboshop & >> $logs_file
    validate $? "Creating application directory for Catalogue"
else
    echo -e "System user roboshop is already exit "{Y}SKIPPING{N}"
fi


echo "$(timestamp) [INFO] Script completed in $SECONDS seconds"
echo "$(timestamp) [INFO] ==== Script ended Exection ============" | tee -a $logs_file