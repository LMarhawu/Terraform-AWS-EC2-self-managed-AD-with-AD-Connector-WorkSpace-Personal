output "vpc_id" {
  value = aws_vpc.marhawu_vpc.id  
}

output "public_subnet_ids" {
  value = aws_subnet.public[*].id
}

output "private_subnet_ids" {
  value = aws_subnet.private[*].id
}

output "security_group_id" {
  value = aws_security_group.marhawu_sg.id
}   

output "adfs_instance_id" {
  value = aws_instance.adfs.id  
}

output "ad_server_instance_id" {
  value = aws_instance.ad_server.id  
}

output "domain_controller_instance_id" {
  value = aws_instance.DController.id  
}

output "nat_gateway_id" {
  value = aws_nat_gateway.marhawu_nat.id
}       

output "internet_gateway_id" {
  value = aws_internet_gateway.marhawu_igw.id
}   

output "public_route_table_id" {
  value = aws_route_table.public_rt.id
}

output "private_route_table_id" {
  value = aws_route_table.private_rt.id
}


output "ad_connector_id" {
  value = aws_directory_service_directory.ad_connector.id
}

output "ad_connector_dns_ips" {
  value = aws_directory_service_directory.ad_connector.dns_ip_addresses
}

output "ad_connector_secret_arn" {
  value = aws_secretsmanager_secret.ad_connector_password.arn
}

output "workspaces_directory_id" {
  value = aws_workspaces_directory.marhawu_workspace_directory.id
}

output "lwazi_workspace_id" {
  value = aws_workspaces_workspace.lwazi_workspace.id
}

output "lwazi_workspace_ip" {
  value = aws_workspaces_workspace.lwazi_workspace.ip_address
}

output "lwazi_workspace_computer_name" {
  value = aws_workspaces_workspace.lwazi_workspace.computer_name
}