variable "aws_region" {
  default = "eu-west-1"
}

variable "vpc_cidr" {
  default = "10.0.0.0/16"
}

variable "public_subnet_cidrs" {
  default = ["10.0.1.0/24", "10.0.2.0/24", "10.0.3.0/24"]
}

variable "private_subnet_cidrs" {
  default = ["10.0.4.0/24", "10.0.5.0/24", "10.0.6.0/24"]
}

variable "availability_zones" {
  default = ["eu-west-1a", "eu-west-1b", "eu-west-1c"]
}

variable "key_name" {
  description = "Name of the key pair for EC2 instances"
  type        = string
  default     = "AD_Server"  
}

variable "ad_connector_domain_name" {
  description = "marhawu.com"
  type = string
  default = "marhawu.com"
  
}

variable "domain_dns_ips" {
  description = "DNS IP of DC's"
  type = list(string)
  default = ["10.0.4.121", "10.0.5.19"]
  
}

variable "wspool_domain_name" {
  description = "Domain name for WorkSpaces Pool"
  type        = string
  default     = "marhawu.com"
}

variable "workspace_ou" {
  description = "Organizational Unit for WorkSpaces machines"
  type        = string
  default     = "OU=Computers,OU=Pools,OU=WorkSpaces,DC=marhawu,DC=com"
}

variable "service_account_secret_arn" {
  description = "ARN of the Secrets Manager secret for service account"
  type        = string
  default     = "arn:aws:secretsmanager:eu-west-1:961646777539:secret:WorkSpacesPoolDomainSecretAD-tf-ZOs9Ko"
}
