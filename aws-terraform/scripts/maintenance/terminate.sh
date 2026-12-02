#!/bin/bash
set -e
# Run from the parent directory containing the Terraform lab folder.
lab_dir=byuieast

if [[ ! -d "$lab_dir" || -L "$lab_dir" ]]; then
    echo "Run this from the original lab directory, with byuieast directly inside it." >&2
    exit 1
fi

echo "WARNING: This destroys all AWS resources managed by this Terraform lab, including its Windows add-on if installed."
echo "After successful destruction it also deletes the local byuieast folder, lab scripts, and generated private keys."
echo "Check that you are in the original lab directory and using the correct AWS lab account."
if ! read -r -p "Type lowercase y to destroy the lab: " answer || [[ "$answer" != y ]]; then
    echo "Canceled. Nothing was deleted."
    exit 0
fi

if ! terraform -chdir="$lab_dir" destroy -auto-approve; then
    echo "Terraform destroy failed. Nothing was deleted locally. Keep byuieast and its state, fix the error, then retry." >&2
    exit 1
fi

rm -rf -- "$lab_dir"
rm -f -- build.sh build201.sh buildwest.sh run.sh run201.sh terminate.sh \
    addvm.sh addwestvm.sh connect.sh installjuiceshop.sh removenat.sh update.sh \
    private_key.pem private_key.key
echo "Terraform destruction completed and the local lab files were removed."
