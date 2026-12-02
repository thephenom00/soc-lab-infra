resource_group_name = "soc-lab"
location = "austriaeast"
admin_username = "azadmin"
home_cidr = "82.142.125.86/32"

jumpbox_size = "Standard_B2ats_v2"
web_size = "Standard_B2als_v2"

home_public_key_path = "~/.ssh/soc-home.pub"
ansible_public_key_path = "~/.ssh/soc-ansible.pub"

elk_location = "belgiumcentral"
elk_size = "Standard_D2as_v4"