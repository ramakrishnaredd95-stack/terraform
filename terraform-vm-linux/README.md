# Linux VM in Canada Central

This root configuration creates one private Ubuntu Linux VM in `canadacentral` using reusable modules from the sibling `../terraform/modules` directory.

## Resources

- Resource group
- Virtual network and subnet
- Network security group with default inbound deny
- Network interface
- One Linux VM with a system-assigned managed identity
- Standard SSD OS disk

The public IP is enabled by default for this requested setup. SSH is permitted only when `allowed_ssh_source_prefixes` contains approved CIDRs; an empty list keeps port 22 blocked.

## Usage

```powershell
Copy-Item terraform.tfvars.example terraform.tfvars
# Edit terraform.tfvars with a real subscription ID and SSH public key.
$env:TF_VAR_ssh_public_key = Get-Content $HOME\.ssh\id_ed25519.pub -Raw
terraform init
terraform fmt -recursive
terraform validate
terraform plan -out=linux-vm.tfplan
terraform show linux-vm.tfplan
```

Apply only after reviewing the saved plan:

```powershell
terraform apply linux-vm.tfplan
```

Never commit `terraform.tfvars`, private keys, state, or plan files.

## GitHub Actions

The workflow in `.github/workflows/terraform.yml` runs formatting, validation, TFLint, and Checkov. Manual `plan` and `apply` operations use Azure OIDC. Configure `AZURE_CLIENT_ID`, `AZURE_TENANT_ID`, `AZURE_SUBSCRIPTION_ID`, `TF_VAR_ADMIN_PASSWORD`, and `TF_VAR_SSH_PUBLIC_KEY` as GitHub secrets. Protect the `production` environment with required reviewers before enabling apply or destroy.
