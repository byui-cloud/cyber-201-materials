# AWS Terraform file catalog

Paths below are relative to `aws-terraform/`. **Built-in** means an active launcher downloads or runs the file, not that every option has been verified on AWS. **Manual** means the file is used independently or supplied as a custom template. **Review** means no built-in launcher selects it; it may still be linked from Canvas or other course materials.

## Student entry points

| File | Status | Role |
| --- | --- | --- |
| `docs/README.md` | Documentation | Deployment, AMI IDs, and plan-only instructions |
| `build.sh` | Built-in | Main menu; selects a built-in template or accepts a custom URL |
| `build201.sh` | Built-in | Virginia base configuration |
| `buildwest.sh` | Built-in | Oregon base configuration |
| `scripts/addons/addvm.sh` | Built-in | Virginia add-ons and custom URL |
| `scripts/addons/addwestvm.sh` | Built-in | Oregon add-ons and custom URL |

## Terraform templates

| Files | Status | Current folder |
| --- | --- | --- |
| `mainubuntu.tf`, `mainawslinux.tf`, `mainawslinuxwithrdsmysql.tf` | Built-in through `build.sh` | `terraform/standalone/` |
| `maindebian.tf` | Manual; documented standalone choice | `terraform/standalone/` |
| [`terraform/oldvms/mainsuse.tf`](../terraform/oldvms/mainsuse.tf) | Archived; documented standalone template | `terraform/oldvms/` |
| `mainbastionjuiceboxeast.tf`, `mainbastionjuiceboxwest.tf` | Built-in regional bases | `terraform/base/` |
| `terraform/addvms/ubuntu.tf`, `terraform/addvms/windows.tf`, `terraform/addvms/dc6.tf` | Built-in Virginia add-ons | `terraform/addvms/` |
| `terraform/addvms/ubuntuwest.tf`, `terraform/addvms/windowswest.tf` | Built-in Oregon add-ons | `terraform/addvms/` |
| [`terraform/oldvms/mainawslinuxeast.tf`](../terraform/oldvms/mainawslinuxeast.tf), [`terraform/oldvms/mainbastion.tf`](../terraform/oldvms/mainbastion.tf), [`terraform/oldvms/mainbastionjuicebox.tf`](../terraform/oldvms/mainbastionjuicebox.tf), [`terraform/oldvms/mainbastionjuiceboxnat.tf`](../terraform/oldvms/mainbastionjuiceboxnat.tf), [`terraform/oldvms/mainbastionjuiceboxnateip.tf`](../terraform/oldvms/mainbastionjuiceboxnateip.tf), [`terraform/oldvms/mainbastionjuicedc6.tf`](../terraform/oldvms/mainbastionjuicedc6.tf) | Archived; review before consolidating | `terraform/oldvms/` |
| [`terraform/oldvms/mainkubernetes.tf`](../terraform/oldvms/mainkubernetes.tf), [`terraform/oldvms/mainredhat.tf`](../terraform/oldvms/mainredhat.tf), [`terraform/oldvms/mainubuntu20.tf`](../terraform/oldvms/mainubuntu20.tf), [`terraform/oldvms/mainwindows.tf`](../terraform/oldvms/mainwindows.tf), [`terraform/oldvms/mainwindows19.tf`](../terraform/oldvms/mainwindows19.tf) | Archived; may be standalone teaching examples | `terraform/oldvms/` |

An add-on is not a standalone Terraform configuration. Both current regional launchers use a local directory named `byuieast`. Disambiguate the directories for new labs before changing that convention; don't move or merge existing Terraform state as part of this cleanup.

## Shell helpers and maintenance

Only the build launchers are files directly under `aws-terraform/`. The other shell scripts are in `scripts/`; use those paths for new downloads. Keep the basename unchanged with `curl -O`. Download a fresh launcher rather than reusing a copy that points to an old path.

| Files | Status | Current folder |
| --- | --- | --- |
| `run.sh`, `run201.sh`, `connect.sh`, `update.sh`, `installjuiceshop.sh` | Built-in dependencies; not all are called directly by students | [`scripts/helpers/`](../scripts/helpers/) |
| `terminate.sh`, `deleteeverything.sh` | Downloaded by launchers; deliberately invoked for cleanup | [`scripts/maintenance/`](../scripts/maintenance/) |
| `fixnat.sh`, `removenat.sh` | Manual-only; no active launcher calls | [`scripts/maintenance/`](../scripts/maintenance/); review cleanup scope |
| `dc6-45274.html` | Manual course asset | [`assets/`](../assets/) |

## Repository checks

From the repository root, run:

```sh
python3 aws-terraform/checks/check-repo.py
python3 aws-terraform/checks/check-repo.py --live
python3 aws-terraform/checks/check-repo.py --launcher-errors
```

The checks cover shell syntax, download targets, and simulated launcher failures. The failure tests use fake package, download, Terraform, and connection commands. They don't provision or delete AWS resources. The current launchers are known to continue after some failures. Treat a failed error-handling test as a blocker for moving files, not as a deployment success.

The three top-level build download URLs are unchanged. Standalone templates, add-on scripts, and the HTML asset formerly at the top level have new URLs. Update handouts and Canvas links that pointed to those files or to old top-level helper and cleanup URLs. Archived templates are now under `terraform/oldvms/`; update any links to the former `oldvms/` location.
