# Azure Environment with Terraform

This repository contains a Terraform project that deploys a simple Azure infrastructure. Basically, it creates a test environment with two resource groups and establishes a private connection between a Storage Account and a Virtual Machine (VM). One resource group contains the Storage Account, while the other contains the VM, VNET, Private DNS Zone, and other resources required to complete this test.

Only this vm-test-1 VM, or any other VM deployed in the same VNET, will be able to access the Storage Account containers. If you try to access the Storage Account from a VM deployed in a different VNET or from your local computer, you won't be able to access it, even if you have the required RBAC roles.

To allow access from VMs in other VNETs, you would need to create a VNET peering connection between both VNETs and a Virtual Network Link to the new VNET in the Private DNS Zone, which contains the DNS record for the Storage Account's Private Endpoint.

Since this environment was created for testing purposes only and is not intended for use in a production environment, the following credentials can be used to access the VM and test the connection: Username and password: **`Testuser1234`**

To deploy the infrastructure, first you need to authenticate to your Azure account from a command line terminal using the following command:

```bash
az login
```

Then, select the subscription where you want to deploy the resources.

After that, navigate to the folder containing the Terraform files and run the following commands to initialize Terraform, format the files, check for errors, preview the changes, and deploy the infrastructure:

```bash
terraform init
terraform fmt -recursive
terraform validate
terraform plan
terraform apply
```
