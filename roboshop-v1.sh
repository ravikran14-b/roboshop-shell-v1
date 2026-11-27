#!/bin/bash

ami_id="ami-0055977a6e828a4f4"
instance_type="t3.micro"
domain_name="ravi-devops.space"
hosted_zone_id="Z02001133BO5RXJUXB0KL"

for instance in $@
do
  echo "creating instance: $instance"

done