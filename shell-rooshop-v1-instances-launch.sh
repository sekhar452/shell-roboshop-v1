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

    if [ "$instance" != "frontend" ]; then
        ip=$(aws ec2 describe-instances \
            --instance-ids "$instance_id" \
            --query 'Reservations[0].Instances[0].PrivateIpAddress' \
            --output text
        )
        r53_record="$instance.$domain_name"
    else
        ip=$(aws ec2 describe-instances \
            --instance-ids "$instance_id" \
            --query 'Reservations[0].Instances[0].PublicIpAddress' \
            --output text
        )
        r53_record="$domain_name"
    fi

    # updating R53 records
    aws route53 change-resource-record-sets \
    --hosted-zone-id "$hosted_zone_id" \
    --change-batch '{
        "Comment": "Updating record via shell script",
        "Changes": [{
            "Action": "UPSERT",
            "ResourceRecordSet": {
                "Name": "'"$r53_record"'",
                "Type": "A",
                "TTL": 1,
                "ResourceRecords": [{
                    "Value": "'"$ip"'"
                }]
            }
        }]
    }'

    echo "Updated Route53 record for $instance"
done





