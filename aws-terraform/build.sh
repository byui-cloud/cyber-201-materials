#!/bin/bash
# Installs terraform, creates a folder, and deploys an EC2 AWS Linux Mate server
# Give execute permissions to this file and run it:
#  curl -O https://byui-cloud.github.io/cyber-201-materials/aws-terraform/build.sh && chmod a+x build.sh && ./build.sh
# git clone https://github.com/tfutils/tfenv.git ~/.tfenv
# mkdir ~/bin
# ln -s ~/.tfenv/bin/* ~/bin/
# tfenv install
# tfenv use
sudo yum install -y yum-utils
sudo yum-config-manager --add-repo https://rpm.releases.hashicorp.com/AmazonLinux/hashicorp.repo
sudo yum -y install terraform

# Next get the terminate.sh file to delete everything when done
# Give execute permissions to this file: chmod a+x terminate.sh
curl -O https://byui-cloud.github.io/cyber-201-materials/aws-terraform/scripts/maintenance/terminate.sh && chmod a+x terminate.sh

#Script to add more vms later
curl -O https://byui-cloud.github.io/cyber-201-materials/aws-terraform/scripts/addons/addvm.sh && chmod a+x addvm.sh

mkdir byuieast
cd byuieast

read -p "Choose the type of servers to deploy:
1. AWS Linux Mate (RDP AND SSH)
2. Ubuntu Server
3. AWS Linux Mate and another VM with JuiceBox
4. AWS EC2 with RDS MYSQL
5. Provide a URL to another terraform .tf file
Enter the number of your choice: " tf_option

case $tf_option in
    1)
        tf_file="https://byui-cloud.github.io/cyber-201-materials/aws-terraform/terraform/standalone/mainawslinux.tf"
        ;;
    2)
        tf_file="https://byui-cloud.github.io/cyber-201-materials/aws-terraform/terraform/standalone/mainubuntu.tf"
        ;;
    3)
        tf_file="https://byui-cloud.github.io/cyber-201-materials/aws-terraform/terraform/base/mainbastionjuicebox2.tf"
        ;;
    4)
        tf_file="https://byui-cloud.github.io/cyber-201-materials/aws-terraform/terraform/standalone/mainawslinuxwithrdsmysql.tf"
        ;;        
    5)
        echo "Look at some .tf files listed here: https://github.com/byui-cloud/cyber-201-materials/tree/main/aws-terraform"
        echo "ex: https://byui-cloud.github.io/cyber-201-materials/aws-terraform/terraform/standalone/maindebian.tf (user: admin)"
        read -p "Enter the URL to a .tf file: " tf_file
        ;;
    *)
        echo "Error: Invalid option. Please select a valid option."
        exit 1
        ;;
esac

curl -O $tf_file
terraform init
terraform apply -auto-approve

cd ..

# Download the script to connect via ssh and give execute permissions to this file: chmod a+x run.sh
curl -O https://byui-cloud.github.io/cyber-201-materials/aws-terraform/scripts/helpers/run.sh && chmod a+x run.sh

# Download the file to remove the nat (It costs a lot per day for a NAT)
# The NAT allows you to download items from the internet on the internal juice shop
# curl -O https://byui-cloud.github.io/cyber-201-materials/aws-terraform/scripts/maintenance/removenat.sh && chmod a+x removenat.sh

echo "Run ./terminate.sh when you are done to delete everything and save your budget." 
echo "If you have trouble connecting, wait a minute and try ./run.sh again."
read -n 1 -s -r -p $'\nPress any key to connect to the instance/VM (./run.sh) or CTRL + C to stop...'

# Next run the run.sh file to connect to the servers
./run.sh
