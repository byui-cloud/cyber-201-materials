# AWS Terraform file catalog

Paths below are relative to `aws-terraform/`. **Built-in** means an active launcher downloads or runs the file, not that every option has been verified on AWS. **Manual** means the file is used independently or supplied as a custom template. **Review** means no built-in launcher selects it; it may still be linked from Canvas or other course materials.

## Student entry points

| File | Status | Role |
| --- | --- | --- |
| `README.md` | Documentation | Deployment, AMI IDs, and plan-only instructions |
| `build.sh` | Built-in | Main menu; selects a built-in template or accepts a custom URL |
| `build201.sh` | Built-in | Virginia base configuration |
| `buildwest.sh` | Built-in | Oregon base configuration |
| `addvm.sh` | Built-in | Virginia add-ons and custom URL |
| `addwestvm.sh` | Built-in | Oregon add-ons and custom URL |

## Terraform templates

| Files | Status | Proposed maintained folder |
| --- | --- | --- |
| `mainubuntu.tf`, `mainawslinux.tf`, `mainawslinuxwithrdsmysql.tf` | Built-in through `build.sh` | `terraform/standalone/` |
| `maindebian.tf` | Manual; documented standalone choice | `terraform/standalone/` |
| [`oldvms/mainsuse.tf`](oldvms/mainsuse.tf) | Archived; documented standalone template | `oldvms/` |
| `mainbastionjuicebox2.tf`, `mainbastionjuiceboxwest.tf` | Built-in regional bases | `terraform/base/` |
| `addvms/ubuntu.tf`, `addvms/windows.tf`, `addvms/dc6.tf` | Built-in Virginia add-ons | `terraform/addons/us-east-1/` |
| `addvms/ubuntuwest.tf`, `addvms/windowswest.tf`, `addvms/vulnpywest.tf` | Built-in Oregon add-ons | `terraform/addons/us-west-2/` |
| [`oldvms/mainawslinuxeast.tf`](oldvms/mainawslinuxeast.tf), [`oldvms/mainbastion.tf`](oldvms/mainbastion.tf), [`oldvms/mainbastionjuicebox.tf`](oldvms/mainbastionjuicebox.tf), [`oldvms/mainbastionjuiceboxnat.tf`](oldvms/mainbastionjuiceboxnat.tf), [`oldvms/mainbastionjuiceboxnateip.tf`](oldvms/mainbastionjuiceboxnateip.tf), [`oldvms/mainbastionjuicedc6.tf`](oldvms/mainbastionjuicedc6.tf) | Archived; review before consolidating | `oldvms/` |
| [`oldvms/mainkubernetes.tf`](oldvms/mainkubernetes.tf), [`oldvms/mainredhat.tf`](oldvms/mainredhat.tf), [`oldvms/mainubuntu20.tf`](oldvms/mainubuntu20.tf), [`oldvms/mainwindows.tf`](oldvms/mainwindows.tf), [`oldvms/mainwindows19.tf`](oldvms/mainwindows19.tf) | Archived; may be standalone teaching examples | `oldvms/` |

An add-on is not a standalone Terraform configuration. Both current regional launchers use a local directory named `byuieast`. Disambiguate the directories for new labs before changing that convention; don't move or merge existing Terraform state as part of this cleanup.

## Shell helpers and maintenance

The maintained copies are in the folders below. The top-level copies of fixnat.sh and removenat.sh were removed; use the maintenance folder for those scripts. The other top-level copies are retained for older launchers and direct cleanup links. Keep the basename unchanged when downloading with `curl -O`.

| Files | Status | Proposed maintained folder |
| --- | --- | --- |
| `run.sh`, `run201.sh`, `connect.sh`, `update.sh`, `installjuiceshop.sh` | Built-in dependencies; not all are called directly by students | [`scripts/helpers/`](scripts/helpers/) |
| `terminate.sh`, `deleteeverything.sh` | Downloaded by launchers; deliberately invoked for cleanup | [`scripts/maintenance/`](scripts/maintenance/) |
| `fixnat.sh`, `removenat.sh` | Manual-only; no active launcher calls | [`scripts/maintenance/`](scripts/maintenance/); review cleanup scope |
| `dc6-45274.html` | Review; no in-repo reference found | Keep at current URL until course materials are checked |

## Checks before moving anything

From the repository root, run:

```sh
python3 aws-terraform/check-repo.py
python3 aws-terraform/check-repo.py --live
python3 aws-terraform/check-repo.py --launcher-errors
```

The checks cover shell syntax, download targets, and simulated launcher failures. The failure tests use fake package, download, Terraform, and connection commands. They don't provision or delete AWS resources. The current launchers are known to continue after some failures. Treat a failed error-handling test as a blocker for moving files, not as a deployment success.

Check Canvas and handout links before retiring any path. Keep existing public shell entry points or compatibility wrappers, and keep working Terraform content at old direct-download URLs. This catalog does not move files or change AWS settings.
