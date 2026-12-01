# SOC lab — Terraform foundation

Creates a resource group, virtual network, subnet, subnet NSG, three Linux VMs, three NICs and one static public IP (12 managed resources, plus the OS disks created by the VM resources).

- Austria East; six vCPUs total, based on the earlier quota report.
- JumpBox: 10.0.0.4, Standard_B2ats_v2, public IP, SSH from your public IPv4 only.
- Web-1: 10.0.0.5, Standard_B2als_v2, private only.
- Web-2: 10.0.0.6, Standard_B2als_v2, private only.
- The subnet is private. Web VMs will not have outbound internet until a load balancer outbound rule or other explicit egress is configured. ELK and load balancing are not part of this foundation.

## Deploy

Run on a local Linux computer with Terraform and Azure CLI installed. Use a new directory; do not overwrite existing Terraform state. If starting from scratch, separately verify and delete only the old disposable soc-lab group after backing up anything needed. Do not delete NetworkWatcherRG.

```bash
az login
az account set --subscription 'Azure for Students'
export ARM_SUBSCRIPTION_ID=$(az account show --query id -o tsv)

mkdir -p ~/.ssh
chmod 700 ~/.ssh
# Generate once; never overwrite existing keys accidentally.
ssh-keygen -t rsa -b 4096 -f ~/.ssh/soc-azure-cli
ssh-keygen -t rsa -b 4096 -N '' -f ~/.ssh/soc-ansible

cp terraform.tfvars.example terraform.tfvars
# Replace the example home_cidr with your actual laptop's public IPv4 /32.
nano terraform.tfvars

terraform init
terraform fmt -recursive
terraform validate
terraform plan -out=foundation.tfplan
terraform apply foundation.tfplan
terraform output
```

The provider's automatic registration is disabled; Microsoft.Compute and Microsoft.Network must already be registered. The VM sizes fit the previously reported quota but are not guaranteed to be available. If a VM creation fails, keep the state, inspect the error, adjust the size, and run a new plan.

## SSH and Ansible

```bash
JUMP_IP=$(terraform output -raw jumpbox_public_ip)
ssh -i ~/.ssh/soc-azure-cli azadmin@$JUMP_IP
```

The two web machines are configured with the dedicated Ansible public key. To use that key from the JumpBox, copy the corresponding private key securely via SSH from your laptop. Never commit it to Git or put it into Terraform state or VM custom data.

```bash
ssh -i ~/.ssh/soc-azure-cli azadmin@$JUMP_IP 'install -d -m 700 ~/.ssh/soc-ansible'
scp -i ~/.ssh/soc-azure-cli ~/.ssh/soc-ansible azadmin@$JUMP_IP:.ssh/soc-ansible/id_rsa
scp -i ~/.ssh/soc-azure-cli ~/.ssh/soc-ansible.pub azadmin@$JUMP_IP:.ssh/soc-ansible/id_rsa.pub
ssh -i ~/.ssh/soc-azure-cli azadmin@$JUMP_IP 'chmod 600 ~/.ssh/soc-ansible/id_rsa; chmod 644 ~/.ssh/soc-ansible/id_rsa.pub'
```

On JumpBox:

```bash
sudo apt update
sudo apt install -y docker.io
sudo systemctl enable --now docker
sudo docker run -it --name ansible -v /home/azadmin/.ssh/soc-ansible:/root/.ssh ubuntu:24.04 bash
```

In the container:

```bash
apt update && apt install -y ansible openssh-client
ssh azadmin@10.0.0.5
# Exit the remote web VM before connecting to the next one.
ssh azadmin@10.0.0.6
```

Verify host fingerprints when connecting. Exit the container and use `sudo docker start -ai ansible` to return. A 1 GiB JumpBox may be tight when installing packages; switch to Standard_B2als_v2 if needed and if available.

## Cost management

```bash
az vm list -g soc-lab --show-details -o table
for vm in JumpBox Web-1 Web-2; do az vm deallocate -g soc-lab -n "$vm"; done
```

Disks, public IP and other chargeable resources may still cost money while VMs are deallocated. To remove the Terraform-managed lab, review `terraform plan -destroy` then run `terraform destroy`. Keep the state and provider lockfile; do not commit state, saved plans, private keys or local tfvars to Git.

This configuration has not been applied against your Azure subscription. Validate locally with the commands above before deployment.
