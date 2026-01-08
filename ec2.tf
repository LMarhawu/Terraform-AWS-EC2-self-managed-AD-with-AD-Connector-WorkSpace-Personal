resource "aws_security_group" "marhawu_sg" {
  name        = "marhawu-sg"
  description = "Security group for Windows instances"
  vpc_id      = aws_vpc.marhawu_vpc.id

  ingress {
    from_port   = 3389
    to_port     = 3389
    protocol    = "tcp"
    cidr_blocks = ["152.110.153.42/32"]
  }

   ingress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = [var.vpc_cidr]
    description = "Allow all traffic from VPC CIDR"
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "marhawu-sg"
    auto-delete = "false"
  }
}


resource "aws_instance" "adfs" {
  ami           = "ami-0c0dd5ec2d91c4221"  
  instance_type = "t3.large"
  subnet_id     = aws_subnet.public[0].id
  key_name      = var.key_name
  vpc_security_group_ids = [aws_security_group.marhawu_sg.id]

  tags = {
    Name = "ADFS-Server"
    auto-delete = "false"
  }
}


resource "aws_instance" "ad_server" {
  ami           = "ami-0c0dd5ec2d91c4221"  
  instance_type = "t3.large"
  subnet_id     = aws_subnet.private[0].id
  key_name      = var.key_name
  vpc_security_group_ids = [aws_security_group.marhawu_sg.id]

  tags = {
    Name = "AD-Server"
    auto-delete = "false"
  }
}


resource "aws_instance" "DController" {
  ami           = "ami-0c0dd5ec2d91c4221"  
  instance_type = "t3.large"
  subnet_id     = aws_subnet.private[1].id
  key_name      = var.key_name
  vpc_security_group_ids = [aws_security_group.marhawu_sg.id]

  tags = {
    Name = "Domain-Controller"
    auto-delete = "false"
  }
}


resource "aws_secretsmanager_secret" "ad_connector_password" {
  name        = "marhawu-ad-connector-password"
  description = "Password for AD Connector service account"

  tags = {
    Name        = "marhawu-ad-connector-password"
    auto-delete = "false"
  }
}

resource "aws_secretsmanager_secret_version" "ad_connector_password" {
  secret_id     = aws_secretsmanager_secret.ad_connector_password.id
  secret_string = jsonencode({
    username = "lwando"
    password = "Lisolethu@2019"
  })
}


resource "aws_directory_service_directory" "ad_connector" {
  name     = "marhawu.com"
  password = jsondecode(aws_secretsmanager_secret_version.ad_connector_password.secret_string)["password"]
  size     = "Small"
  type     = "ADConnector"

  connect_settings {
    customer_dns_ips  = ["10.0.4.86", "10.0.5.210"]
    customer_username = jsondecode(aws_secretsmanager_secret_version.ad_connector_password.secret_string)["username"]
    subnet_ids        = [aws_subnet.private[0].id, aws_subnet.private[1].id]
    vpc_id            = aws_vpc.marhawu_vpc.id
  }

  tags = {
    Name        = "marhawu-ad-connector"
    auto-delete = "false"
  }
}


resource "aws_workspaces_directory" "marhawu_workspace_directory" {
  directory_id = aws_directory_service_directory.ad_connector.id
  subnet_ids   = [aws_subnet.private[0].id, aws_subnet.private[1].id]

  self_service_permissions {
    change_compute_type  = true
    increase_volume_size = true
    rebuild_workspace    = true
    restart_workspace    = true
    switch_running_mode  = true
  }

  workspace_access_properties {
    device_type_android    = "ALLOW"
    device_type_chromeos   = "ALLOW"
    device_type_ios        = "ALLOW"
    device_type_linux      = "ALLOW"
    device_type_osx        = "ALLOW"
    device_type_web        = "ALLOW"
    device_type_windows    = "ALLOW"
    device_type_zeroclient = "ALLOW"
  }

  workspace_creation_properties {
    enable_internet_access              = true
    enable_maintenance_mode             = true
    user_enabled_as_local_administrator = true
  }

  tags = {
    Name        = "marhawu-workspace-directory"
    auto-delete = "false"
  }
}


resource "aws_workspaces_workspace" "lwazi_workspace" {
  directory_id = aws_workspaces_directory.marhawu_workspace_directory.id
  bundle_id    = "wsb-1bpbv1wvn"
  user_name    = "lwazi"

  root_volume_encryption_enabled = false
  user_volume_encryption_enabled = false

  workspace_properties {
    compute_type_name                         = "STANDARD"
    user_volume_size_gib                      = 50
    root_volume_size_gib                      = 80
    running_mode                              = "AUTO_STOP"
    running_mode_auto_stop_timeout_in_minutes = 60
  }

  tags = {
    Name        = "lwazi-workspace"
    auto-delete = "false"
  }

  depends_on = [aws_workspaces_directory.marhawu_workspace_directory]
}