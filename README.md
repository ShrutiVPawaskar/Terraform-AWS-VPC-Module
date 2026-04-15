# Terraform AWS VPC Module

This Terraform project creates a complete AWS Virtual Private Cloud (VPC) infrastructure with public and private subnets, internet gateway, NAT gateways, and associated route tables.

## Architecture

The module creates:
- A custom VPC with specified CIDR block
- Public subnets with internet access via Internet Gateway
- Private subnets with outbound internet access via NAT Gateways
- Route tables and associations for proper traffic routing
- Elastic IPs and NAT Gateways for private subnet internet access

<img src="images/architecture.png" width="600" height="350" />

## Prerequisites

- [Terraform](https://www.terraform.io/downloads.html) >= 1.0
- AWS CLI configured with appropriate credentials
- AWS account with permissions to create VPC resources

## Usage

1. Clone or download this repository
2. Navigate to the project directory
3. Initialize Terraform:
   ```bash
   terraform init
   ```
4. Review the plan:
   ```bash
   terraform plan
   ```
5. Apply the configuration:
   ```bash
   terraform apply
   ```

## Variables

| Variable | Description | Default |
|----------|-------------|---------|
| `aws_region` | AWS region for resource deployment | See variables.tf |
| `vpc_name` | Name tag for the VPC | See variables.tf |
| `ipv4_cidr` | IPv4 CIDR block for the VPC | See variables.tf |
| `vpc_tenancy` | Instance tenancy for the VPC | `default` |
| `vpc_subnet_config_pub` | Configuration map for public subnets | See variables.tf |
| `vpc_subnet_config_pri` | Configuration map for private subnets | See variables.tf |
| `int_gwy_name` | Name tag for the Internet Gateway | `IntGwy_CorpProd` |

### Subnet Configuration Format

Public and private subnet configurations use the following map structure:
```hcl
{
  "Subnet_Name" = {
    az     = "availability-zone"
    subnet = "cidr-block"
    type   = "Public/Private"
  }
}
```

## Outputs

| Output | Description |
|--------|-------------|
| `vpc_id` | The ID of the created VPC |

## Module Structure

```
├── main.tf                 # Main configuration and module call
├── variables.tf            # Variable definitions
├── modules/
│   └── vpc/
│       └── main.tf         # VPC module implementation
└── README.md               # This file
```

## Customization

- Modify `variables.tf` to change default values
- Add more subnets by updating the `vpc_subnet_config_pub` and `vpc_subnet_config_pri` maps
- Adjust CIDR blocks according to your network requirements
- Change the AWS region as needed

## Cleanup

To destroy the created resources:
```bash
terraform destroy
```

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Test thoroughly
5. Submit a pull request

## License

This project is open source. Please check the license file for details.