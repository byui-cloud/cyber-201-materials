#!/bin/bash
# curl -O https://byui-cloud.github.io/cyber-201-materials/aws-terraform/buildwest.sh && chmod a+x buildwest.sh && ./buildwest.sh
# https://developer.hashicorp.com/terraform/tutorials/aws-get-started/install-cli
# Install terraform
sudo yum install -y yum-utils
sudo yum-config-manager --add-repo https://rpm.releases.hashicorp.com/AmazonLinux/hashicorp.repo
sudo yum -y install terraform

# Next get the terminate.sh file to delete everything when done
# Give execute permissions to this file: chmod a+x terminate.sh
curl -O https://byui-cloud.github.io/cyber-201-materials/aws-terraform/scripts/maintenance/terminate.sh && chmod a+x terminate.sh

#Script to add more vms later
curl -O https://byui-cloud.github.io/cyber-201-materials/aws-terraform/scripts/addons/addwestvm.sh && chmod a+x addwestvm.sh

# Create some directories for the terraform scripts
mkdir byuieast
cd byuieast
# Download and run the terraform script to deploy the resources
curl -O https://byui-cloud.github.io/cyber-201-materials/aws-terraform/terraform/base/mainbastionjuiceboxwest.tf
terraform init
terraform apply -auto-approve
cd ..

# Download the script to connect via ssh and give execute permissions to this file: chmod a+x run201.sh
curl -O https://byui-cloud.github.io/cyber-201-materials/aws-terraform/scripts/helpers/run201.sh && chmod a+x run201.sh

# Download the deleteeverything script if needed
curl -O https://byui-cloud.github.io/cyber-201-materials/aws-terraform/scripts/maintenance/deleteeverything.sh && chmod a+x deleteeverything.sh

echo "Run ./terminate.sh to delete everything." 
echo "If you have trouble connecting, wait a minute and try ./run201.sh again."
read -n 1 -s -r -p $'\nPress any key to connect to the instance/VM (./run201.sh) or CTRL + C to stop...'

# Next run the run201.sh file to connect to the servers
./run201.sh
