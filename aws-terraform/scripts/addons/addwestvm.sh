#!/bin/bash
set -e -o pipefail
#  curl -O https://byui-cloud.github.io/cyber-201-materials/aws-terraform/scripts/addons/addwestvm.sh && chmod a+x addwestvm.sh && ./addwestvm.sh

cd byuieast
if [[ ! -f mainbastionjuiceboxwest.tf ]]; then
    echo "Run this from the directory where you ran buildwest.sh." >&2
    exit 1
fi

read -p "Choose the type of servers to deploy:
1. Ubuntu Server West
2. Windows Server West
3. Provide a URL to another terraform .tf file
Enter the number of your choice: " tf_option

case $tf_option in
    1)
        tf_file="https://byui-cloud.github.io/cyber-201-materials/aws-terraform/terraform/addvms/ubuntuwest.tf"
        ;;
    2)
        tf_file="https://byui-cloud.github.io/cyber-201-materials/aws-terraform/terraform/addvms/windowswest.tf"
        ;;
    3)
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
    windows_id=$(terraform output -raw windows_west_instance_id)
    windows_ip=$(terraform output -raw windows_west_private_ip)
    bastion_ip=$(terraform output -raw windows_west_bastion_public_ip)
    cat <<EOF
Get the Administrator password from the directory containing your lab key:
  aws ec2 get-password-data --region us-west-2 --instance-id $windows_id --priv-launch-key private_key.pem

On the computer running your Remote Desktop client, open this SSH tunnel:
  ssh -i private_key.pem -N -o ExitOnForwardFailure=yes -L 127.0.0.1:13389:$windows_ip:3389 ec2-user@$bastion_ip

Keep the tunnel open. In Remote Desktop, connect to 127.0.0.1:13389 as Administrator.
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
