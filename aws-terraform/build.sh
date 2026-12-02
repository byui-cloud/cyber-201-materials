#!/bin/bash
set -e
# Download and run this launcher from a fresh working directory.
# curl -fLO https://byui-cloud.github.io/cyber-201-materials/aws-terraform/build.sh && chmod a+x build.sh && ./build.sh
trap 'echo "Build stopped. If byuieast exists, keep it available for inspection or cleanup." >&2' ERR

base="https://byui-cloud.github.io/cyber-201-materials/aws-terraform"
lab_dir=byuieast

existing_lab() {
    echo "Cannot start a new lab: $lab_dir already exists in this directory." >&2
    echo "Inspect it with terraform -chdir=byuieast state list, or start in a different parent directory." >&2
    echo "Do not delete the folder if it contains Terraform state for live resources." >&2
}

# Refuse to touch an existing lab, even if the path is a file or broken symlink.
if [[ -e "$lab_dir" || -L "$lab_dir" ]]; then
    existing_lab
    exit 1
fi

download() (
    url=$1
    dest=$2
    temp=$(mktemp "${dest}.download.XXXXXX")
    trap 'rm -f -- "$temp"' EXIT
    curl -fsSL -o "$temp" -- "$url"
    [[ -s "$temp" ]] || { echo "Download was empty: $url" >&2; exit 1; }
    if [[ ${3:-} == yes ]]; then chmod a+x "$temp"; fi
    mv -- "$temp" "$dest"
)

read -r -p "Choose the type of servers to deploy:
1. AWS Linux
2. Ubuntu Server
3. AWS Linux DCV and another VM with JuiceBox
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
        tf_file="https://byui-cloud.github.io/cyber-201-materials/aws-terraform/terraform/base/mainbastionjuiceboxeast.tf"
        ;;
    4)
        tf_file="https://byui-cloud.github.io/cyber-201-materials/aws-terraform/terraform/standalone/mainawslinuxwithrdsmysql.tf"
        ;;
    5)
        echo "Look at some .tf files listed here: https://github.com/byui-cloud/cyber-201-materials/tree/main/aws-terraform"
        echo "ex: https://byui-cloud.github.io/cyber-201-materials/aws-terraform/terraform/standalone/maindebian.tf (user: admin)"
        read -r -p "Enter the URL to a .tf file: " tf_file
        ;;
    *)
        echo "Error: Invalid option. Please select a valid option."
        exit 1
        ;;
esac

tf_name=${tf_file##*/}
if [[ ! $tf_name =~ ^[A-Za-z0-9_.-]+\.tf$ ]]; then
    echo "Use a direct URL to a .tf file." >&2
    exit 1
fi
if ! mkdir -- "$lab_dir"; then
    echo "Could not create $lab_dir. Check whether it exists or the parent directory is writable." >&2
    exit 1
fi

if ! command -v terraform >/dev/null 2>&1; then
    sudo yum install -y yum-utils
    sudo yum-config-manager --add-repo https://rpm.releases.hashicorp.com/AmazonLinux/hashicorp.repo
    sudo yum -y install terraform
fi

download "$base/scripts/maintenance/terminate.sh" terminate.sh yes
download "$base/scripts/addons/addvm.sh" addvm.sh yes
download "$base/scripts/helpers/run.sh" run.sh yes
download "$tf_file" "$lab_dir/$tf_name"

# Show the plan, then apply exactly that plan without prompting.
terraform -chdir="$lab_dir" init
plan_dir=$(mktemp -d /tmp/cyber201-plan.XXXXXX)
trap 'rm -rf -- "$plan_dir"' EXIT
terraform -chdir="$lab_dir" plan -input=false -out="$plan_dir/lab.tfplan"
terraform -chdir="$lab_dir" apply -input=false "$plan_dir/lab.tfplan"
rm -rf -- "$plan_dir"
trap - EXIT

echo "When finished, run ./terminate.sh from this directory to destroy the lab."
if read -r -n 1 -p $'\nPress any key to connect (./run.sh) or Ctrl+C to stop...'; then
    printf '\n'
    ./run.sh
fi
