#!/bin/bash

ami_id="ami-0055977a6e828a4f4"
instance_type="t3.micro"
domain_name="sekhardaws92.store"
hosted_zone_id="Z017614227NN8IYIJA7QE"

for instance in $@

do

    echo "Creating Instance: $instance"

    instance_id=$(aws ec2 run-instances \
        --image-id=$ami_id \
        --instance-type=$instance_type \
        --security-groups "roboshop-common" "roboshop-$instance"-security-group \
        --tag-specifications "ResourceType=instance,Tags=[{Key=Name,Value=Roboshop-$instance}]" \
        --query 'Instances[0].InstanceId' \
        --output text
    )

    echo "Instance Id: $instance_id"

done





