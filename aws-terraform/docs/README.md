# Cyber 201 student materials
These files you can run in AWS with terraform to set up a bastion host VM.
They also will allow you to create a VPC so that you can have an internal network that will allow you to RDP into the bastion host and then view the juicebox website and do security activities on it.

See the [file catalog](FILE-CATALOG.md) for the role of each template and script.

## Deploy from the AWS lab shell

From a fresh working directory in your assigned AWS lab, run one of the following in CloudShell in the N. Virginia region:

```bash
curl -O https://byui-cloud.github.io/cyber-201-materials/aws-terraform/build.sh && chmod a+x build.sh && ./build.sh
```

```bash
curl -O https://byui-cloud.github.io/cyber-201-materials/aws-terraform/build201.sh && chmod a+x build201.sh && ./build201.sh
```

The build.sh let's you choose a few options of servers to deploy. The build201.sh deploys three servers:\
1- An AWS Linux bastion host with a public IP to ssh into first and installs DCV and X11 so you can use the GUI and web browser.\
2- An AWS Linux with an internal IP only. It is vulnerable and has OWASP Juicebox on it running in a docker container.\
3- An AWS Linux NAT server so that the internal VM with juicebox can install things from the internet.\
After either script, you can also run ./addvm.sh to add some additional VMS. 

For the standalone Ubuntu Server lab, choose **2. Ubuntu Server** when prompted. The build scripts show the Terraform plan and then apply it automatically, without asking for confirmation. If `byuieast` already exists, the build stops without changing it. Inspect the existing lab with `terraform -chdir=byuieast state list` or use a different parent directory for a new lab.

## Current AMIs for the standard OS templates

These are x86_64 images. AMI IDs are regional, so use the template for your lab's AWS region. The Ubuntu templates and the SUSE template use `t3.micro`; the Debian template keeps `t2.micro`.

| Terraform file | AWS region | OS image | AMI ID | Instance type |
| --- | --- | --- | --- | --- |
| [`mainubuntu.tf`](../terraform/standalone/mainubuntu.tf) | `us-east-1` (N. Virginia) | Ubuntu Server 26.04 LTS | `ami-02fffd5f990bcc920` | `t3.micro` |
| [`terraform/addvms/ubuntu.tf`](../terraform/addvms/ubuntu.tf) | `us-east-1` (N. Virginia) | Ubuntu Server 26.04 LTS | `ami-02fffd5f990bcc920` | `t3.micro` |
| [`terraform/addvms/ubuntuwest.tf`](../terraform/addvms/ubuntuwest.tf) | `us-west-2` (Oregon) | Ubuntu Server 26.04 LTS | `ami-01efcd02dec460269` | `t3.micro` |
| [`maindebian.tf`](../terraform/standalone/maindebian.tf) | `us-east-1` (N. Virginia) | Debian 12 (Bookworm, in LTS) | `ami-0aaa080b188d1001b` | `t2.micro` |
| [`terraform/oldvms/mainsuse.tf`](../terraform/oldvms/mainsuse.tf) | `us-east-1` (N. Virginia) | SUSE Linux Enterprise Server 16.1 (on demand) | `ami-0c7ef3890ba2d7ee7` | `t3.micro` |

### Preview a plan before deploying

Use a fresh directory with just the selected standalone `.tf` file to check a new lab configuration. Files under `terraform/addvms/` are add-ons, not standalone templates; they need the matching regional base configuration. Use the intended AWS lab account and region.

```sh
terraform init
terraform plan
```

Both the main build scripts and the add-on launchers apply automatically. To preview without creating or changing resources, use the commands above instead of a launcher. Review the plan before applying, especially in an existing lab: changing an AMI can replace an instance. If you downloaded a template before these updates, download a fresh copy before testing.

**Verification:** The updated copies passed Terraform syntax and initialization checks. A local provider startup restriction prevented full plans from completing. EC2 boot and access in AWS Academy have not been verified.

### Windows Server and Other add-ons

From the same directory where you ran the regional build script you can run `./addvm.sh` (`./addwestvm.sh` for Oregon) and choose a server or the **Windows Server**. Both use the regional AWS-published Windows Server 2025 Full Base AMI on `t3.small`.

After Terraform succeeds, the launcher shows the public IPv4 address and the command to retrieve the Administrator password. Run that command from the directory with `private_key.pem`. If the password is not ready, wait a few minutes and retry. Connect directly to the displayed address in your Remote Desktop client as `Administrator`; no SSH tunnel is needed.

These short-lived lab VMs allow TCP 3389 from any IPv4 address. Do not store sensitive data on them, and stop or destroy them when the lab is done. A public IPv4 address can change after a stop and start.

## Destroy the lab when you finish

Use the same AWS lab account and CloudShell region you used to deploy. Go to the original working directory that contains `byuieast` (do not run the script from inside `byuieast`). Download a fresh copy of the [cleanup script](../scripts/maintenance/terminate.sh), even if you already have an older copy:

```bash
curl -fLo terminate.sh https://byui-cloud.github.io/cyber-201-materials/aws-terraform/scripts/maintenance/terminate.sh
bash terminate.sh
```

Type lowercase `y` only after confirming you are in the right lab. This destroys resources Terraform manages in that lab, including any Windows add-on, and then deletes the local lab folder and generated keys. If Terraform reports an error, keep `byuieast` and its state, fix the error, and rerun the script. Don't delete the folder by hand while resources still exist.

Check the AWS console afterward in the lab's region for any resources you created outside Terraform. The script cannot clean those up.
