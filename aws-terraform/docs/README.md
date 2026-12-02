# Cyber 201 student materials
These files you can run in AWS with terraform to set up a bastion host VM.
They also will allow you to create a VPC so that you can have an internal network that will allow you to RDP into the bastion host and then view the juicebox website and do security activities on it.

See the [file catalog](FILE-CATALOG.md) for the role of each template and script.

## Deploy from the AWS lab shell

From a fresh working directory in your assigned AWS lab, run one of the following:

```bash
curl -O https://byui-cloud.github.io/cyber-201-materials/aws-terraform/build.sh && chmod a+x build.sh && ./build.sh
```

```bash
curl -O https://byui-cloud.github.io/cyber-201-materials/aws-terraform/build201.sh && chmod a+x build201.sh && ./build201.sh
```

For the standalone Ubuntu Server lab, choose **2. Ubuntu Server** when prompted. The launcher runs `terraform apply -auto-approve` and creates AWS resources. If you only want to preview changes, use the plan-only steps below instead.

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

The `build*.sh` and add-on launchers run `terraform apply -auto-approve`, so don't use them just to preview changes. Review the plan before applying, especially in an existing lab: changing an AMI can replace an instance. If you downloaded a template before these updates, download a fresh copy before testing.

**Verification:** The updated copies passed Terraform syntax and initialization checks. A local provider startup restriction prevented full plans from completing. EC2 boot and access in AWS Academy have not been verified.

### Oregon Windows Server add-on

Run `./addwestvm.sh` from the same directory where you ran `buildwest.sh`, then select **3. Windows Server West**. The template resolves the current AWS-published Windows Server 2025 Full Base AMI in `us-west-2` via Systems Manager and uses `t3.small`. This needs permission to read the public AMI parameter.

After Terraform succeeds, the launcher prints the command to retrieve the Administrator password and the SSH tunnel command. Run the tunnel on the computer running your Remote Desktop client, using a local copy of the lab key. Keep that terminal open and connect to `127.0.0.1:13389` as `Administrator`. Public RDP is not enabled. If the password is not available yet, wait a few minutes and retry.
