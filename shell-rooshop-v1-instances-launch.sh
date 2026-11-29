#!/bin/bash

ami_id="ami-0055977a6e828a4f4"
instance_type="t3.micro"
domain_name="sekhardaws92.store"
hosted_zone_id="Z017614227NN8IYIJA7QE"

for instance in $@

do
    echo "Creating Instance: $instance"

    sg_ids=$(aws ec2 describe-security-groups \
        --filters "Name=group-name,Values=roboshop-common,roboshop-$instance" \
        --query "SecurityGroups[*].GroupId" \
        --output text)

    instance_id=$(aws ec2 run-instances \
        --image-id=$ami_id \
        --instance-type=$instance_type \
        --security-group-ids $sg_ids \
        --tag-specifications "ResourceType=instance,Tags=[{Key=Name,Value=$instance}]" \
        --query 'Instances[0].InstanceId' \
        --output text
    )

    echo "Instance Id: $instance_id"
done




