#!/bin/bash
set -e -o pipefail
#  curl -O https://byui-cloud.github.io/cyber-201-materials/aws-terraform/scripts/addons/addvm.sh && chmod a+x addvm.sh && ./addvm.sh

cd byuieast
if [[ ! -f mainbastionjuiceboxeast.tf ]]; then
    echo "Run this from the directory where you ran build201.sh." >&2
    exit 1
fi

read -p "Choose the type of servers to deploy:
1. DC6
2. Ubuntu Server
3. Windows Server
4. Provide a URL to another terraform .tf file
Enter the number of your choice: " tf_option

case $tf_option in
    1)
        tf_file="https://byui-cloud.github.io/cyber-201-materials/aws-terraform/terraform/addvms/dc6.tf"
        ;;
    2)
        tf_file="https://byui-cloud.github.io/cyber-201-materials/aws-terraform/terraform/addvms/ubuntu.tf"
        ;;
    3)
        tf_file="https://byui-cloud.github.io/cyber-201-materials/aws-terraform/terraform/addvms/windows.tf"
        ;;
    4)
        echo "Look at some .tf files listed here: https://github.com/byui-cloud/cyber-201-materials/tree/main/aws-terraform/terraform/"
        echo "ex: https://byui-cloud.github.io/cyber-201-materials/aws-terraform/terraform/standalone/maindebian.tf (user: admin)"
        read -p "Enter the URL to a .tf file: " tf_file
        ;;
    *)
        echo "Error: Invalid option. Please select a valid option."
        exit 1
        ;;
esac

# Keep the previous template intact if the download fails.
tf_name=${tf_file##*/}
if [[ ! $tf_name =~ ^[A-Za-z0-9_.-]+\.tf$ ]]; then
    echo "Use a direct URL to a .tf file." >&2
    exit 1
fi
tmp_file=$(mktemp .addon.XXXXXX)
trap 'rm -f -- "$tmp_file"' EXIT
curl -fsSL -o "$tmp_file" -- "$tf_file"
[[ -s $tmp_file ]] || { echo "The Terraform download was empty." >&2; exit 1; }
mv -- "$tmp_file" "$tf_name"
trap - EXIT
terraform apply -auto-approve

if [[ $tf_option == 3 ]]; then
    windows_id=$(terraform output -raw windows_east_instance_id)
    windows_ip=$(terraform output -raw windows_east_public_ip)
    cat <<EOF
Get the Administrator password from the directory containing your lab key:
  aws ec2 get-password-data --region us-east-1 --instance-id $windows_id --priv-launch-key private_key.pem --query PasswordData --output text

In Remote Desktop, connect to $windows_ip:3389 as Administrator. No SSH tunnel is required.
This lab allows RDP from any IPv4 address. Shut down or destroy the VM when finished.
EOF
    exit 0
fi

cd ..

# Download the script to connect via ssh and give execute permissions to this file: chmod a+x run201.sh
curl -O https://byui-cloud.github.io/cyber-201-materials/aws-terraform/scripts/helpers/run201.sh && chmod a+x run201.sh

echo "If you have trouble connecting, wait a minute and try ./run201.sh again."
read -n 1 -s -r -p $'\nPress any key to connect to the instance/VM (./run201.sh) or CTRL + C to stop...'

# Next run the run201.sh file to connect to the servers
./run201.sh
