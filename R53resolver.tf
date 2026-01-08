# Security Group for Route 53 Resolver Endpoint
resource "aws_security_group" "r53_resolver_sg" {
  name        = "marhawu-r53-resolver-sg"
  description = "Security group for Route 53 Resolver Endpoint"
  vpc_id      = aws_vpc.marhawu_vpc.id

  egress {
    from_port   = 53
    to_port     = 53
    protocol    = "udp"
    cidr_blocks = [var.vpc_cidr]
  }

  egress {
    from_port   = 53
    to_port     = 53
    protocol    = "tcp"
    cidr_blocks = [var.vpc_cidr]
  }

  tags = {
    Name        = "marhawu-r53-resolver-sg"
    auto-delete = "false"
  }
}

# Route 53 Resolver Outbound Endpoint
resource "aws_route53_resolver_endpoint" "outbound" {
  name      = "marhawu-outbound-resolver"
  direction = "OUTBOUND"

  security_group_ids = [aws_security_group.r53_resolver_sg.id]

  ip_address {
    subnet_id = aws_subnet.private[0].id
  }

  ip_address {
    subnet_id = aws_subnet.private[1].id
  }

  tags = {
    Name        = "marhawu-outbound-resolver"
    auto-delete = "false"
  }
}

# Route 53 Resolver Rule - Forward DNS queries for AD domain
resource "aws_route53_resolver_rule" "ad_forward" {
  name                 = "marhawu-ad-forward-rule"
  domain_name          = "marhawu.com"
  rule_type            = "FORWARD"
  resolver_endpoint_id = aws_route53_resolver_endpoint.outbound.id

  target_ip {
    ip   = aws_instance.ad_server.private_ip
    port = 53
  }

  target_ip {
    ip   = aws_instance.DController.private_ip
    port = 53
  }

  tags = {
    Name        = "marhawu-ad-forward-rule"
    auto-delete = "false"
  }
}

# Associate the resolver rule with the VPC
resource "aws_route53_resolver_rule_association" "ad_forward_assoc" {
  resolver_rule_id = aws_route53_resolver_rule.ad_forward.id
  vpc_id           = aws_vpc.marhawu_vpc.id

  name = "marhawu-ad-forward-assoc"
}