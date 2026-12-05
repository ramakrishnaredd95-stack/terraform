subscription_id = "16d60876-2016-4013-9895-cc00224e539c"
project_name    = "sampleapp"
location        = "canadacentral"
vm_name         = "sampleapp-linux01"
vm_size         = "Standard_B2s"
admin_username  = "azureadmin"
admin_password  = "P@ssw0rd123!" # Provide this through

# Provide this through a secure, untracked tfvars file or environment variable.
# ssh_public_key = "ssh-ed25519 AAAA..."

vnet_address_space          = ["10.30.0.0/16"]
subnet_address_prefix       = "10.30.1.0/24"
allowed_ssh_source_prefixes = []
os_disk_size_gb             = 64

tags = {
  environment = "dev"
  owner       = "platform-team"
  managed_by  = "terraform"
}
