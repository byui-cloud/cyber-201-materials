#!/bin/bash
set -e
# Download and run this launcher from a fresh working directory.
# curl -fLO https://byui-cloud.github.io/cyber-201-materials/aws-terraform/buildwest.sh && chmod a+x buildwest.sh && ./buildwest.sh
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

tf_file="$base/terraform/base/mainbastionjuiceboxwest.tf"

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
download "$base/scripts/addons/addwestvm.sh" addwestvm.sh yes
download "$base/scripts/helpers/run201.sh" run201.sh yes
download "$base/scripts/maintenance/deleteeverything.sh" deleteeverything.sh yes
download "$tf_file" "$lab_dir/$tf_name"

# Apply shows the plan and requires Terraform's interactive yes before any changes.
terraform -chdir="$lab_dir" init
terraform -chdir="$lab_dir" apply -input=true -auto-approve=false

echo "When finished, run ./terminate.sh from this directory to destroy the lab."
if read -r -n 1 -p $'\nPress any key to connect (./run201.sh) or Ctrl+C to stop...'; then
    printf '\n'
    ./run201.sh
fi
