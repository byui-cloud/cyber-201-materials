#!/bin/bash

# Confirm before either cleanup block or any AWS or Terraform command runs.
if [[ ! -t 0 ]]; then
  printf '%s\n' 'Cleanup cancelled: run this script in an interactive terminal.' >&2
  exit 1
fi

cat >&2 <<'WARNING'
WARNING: This is destructive. Use only in a dedicated, disposable lab account.

The AWS CLI portion attempts to terminate EC2 instances with lab names in
the active account and region. It attempts to delete Bastion and Internal
security groups in VPCs tagged Name=team_vpc.

Terraform will attempt to destroy resources managed by the local byuieast/
workspace. This script also removes local Terraform state, SSH keys, and helper
files from the current directory; the original cleanup can remove state even
if Terraform destroy fails.
WARNING
printf 'Current directory: %s\n' "$PWD" >&2
printf 'Verify your AWS account, region, and Terraform workspace before continuing.\n' >&2
printf 'Type y and press Enter to proceed; anything else cancels [y/N]: ' >&2
if ! IFS= read -r answer || [[ "$answer" != y ]]; then
  printf '\n%s\n' 'Cleanup cancelled. No changes made.' >&2
  exit 0
fi

# deletes the resources
# curl -O https://byui-cloud.github.io/cyber-201-materials/aws-terraform/scripts/maintenance/deleteeverything.sh && chmod a+x deleteeverything.sh
# Specify the directory path
directory="byuieast"

rm build.sh
rm buildwest.sh
rm run.sh

# Check if the directory exists
if [ -d "$directory" ]; then
    cd byuieast
    terraform destroy --auto-approve
    rm -R ../byuieast/
    # Run this if you have a leftover file
    rm ../terminate.sh
    cd ..
else
  echo "Directory does not exist."
fi

# Remove if the 201 options was run
rm -fR byuieast/
rm -f private_key.pem
rm -f private_key.key
rm -f build201.sh
rm -f run201.sh

# Remove other files
rm connect.sh
rm installjuiceshop.sh
rm removenat.sh
rm update.sh
rm -fR bin/ 
rm deleteeverything.sh
rm terminate.sh
rm addvm.sh
rm addwestvm.sh
rm -fR newvm/ 

# Replace the instance names in the array with the actual names of your instances
instance_names=("bastion_host" "owasp-nat" "owasp-juice")

for instance_name in "${instance_names[@]}"; do
    # Terminate instances with the specified name directly
    aws ec2 terminate-instances --instance-ids $(aws ec2 describe-instances --filters "Name=tag:Name,Values=$instance_name" --query 'Reservations[].Instances[].InstanceId' --output text)

    echo "Termination request sent for instances with Name '$instance_name'."
done >/dev/null


# Delete only the two lab security groups, and only inside VPCs tagged team_vpc.
if ! vpc_ids=$(aws ec2 describe-vpcs --filters 'Name=tag:Name,Values=team_vpc' --query 'Vpcs[].VpcId' --output text); then
  printf '%s\n' 'Unable to list VPCs tagged team_vpc.' >&2
  exit 1
fi

status=0
for vpc_id in $vpc_ids; do
  [[ "$vpc_id" == vpc-* ]] || continue
  for group_name in Bastion Internal; do
    if ! group_ids=$(aws ec2 describe-security-groups \
        --filters "Name=vpc-id,Values=$vpc_id" "Name=group-name,Values=$group_name" \
        --query 'SecurityGroups[].GroupId' --output text); then
      printf 'Unable to list security group %s in %s.\n' "$group_name" "$vpc_id" >&2
      status=1
      continue
    fi
    for group_id in $group_ids; do
      [[ "$group_id" == sg-* ]] || continue
      if aws ec2 delete-security-group --group-id "$group_id"; then
        printf 'Deleted security group %s (%s) in %s.\n' "$group_name" "$group_id" "$vpc_id"
      else
        printf 'Unable to delete security group %s (%s) in %s.\n' "$group_name" "$group_id" "$vpc_id" >&2
        status=1
      fi
    done
  done
done
exit "$status"
