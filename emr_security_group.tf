
# Master to Service access security group rule on port 9443
resource "aws_security_group_rule" "master_to_service" {
  type                     = "ingress"
  from_port                = 9443
  to_port                  = 9443
  protocol                 = "tcp"
  source_security_group_id = aws_security_group.emr_master.id
  security_group_id        = aws_security_group.emr_service.id
  description              = "Allow traffic from EMR master to service access security group on port 9443"
}

# Additional common ports for EMR service access
resource "aws_security_group_rule" "master_to_service_8443" {
  type                     = "ingress"
  from_port                = 8443
  to_port                  = 8443
  protocol                 = "tcp"
  source_security_group_id = aws_security_group.emr_master.id
  security_group_id        = aws_security_group.emr_service.id
  description              = "Allow traffic from EMR master to service access security group on port 8443"
}

# EMR slave to Service access security group
resource "aws_security_group_rule" "slave_to_service" {
  type                     = "ingress"
  from_port                = 9443
  to_port                  = 9443
  protocol                 = "tcp"
  source_security_group_id = aws_security_group.emr_slave.id
  security_group_id        = aws_security_group.emr_service.id
  description              = "Allow traffic from EMR slave to service access security group on port 9443"
}

# Update the service access security group to include additional required rules
resource "aws_security_group_rule" "service_self_reference" {
  type                     = "ingress"
  from_port                = 0
  to_port                  = 65535
  protocol                 = "tcp"
  self                     = true
  security_group_id        = aws_security_group.emr_service.id
  description              = "Allow traffic within service access security group"
}

# Service to Master security group
resource "aws_security_group_rule" "service_to_master" {
  type                     = "ingress"
  from_port                = 8443
  to_port                  = 8443
  protocol                 = "tcp"
  source_security_group_id = aws_security_group.emr_service.id
  security_group_id        = aws_security_group.emr_master.id
  description              = "Allow traffic from Service to EMR master"
}

# Service to Slave security group
resource "aws_security_group_rule" "service_to_slave" {
  type                     = "ingress"
  from_port                = 8443
  to_port                  = 8443
  protocol                 = "tcp"
  source_security_group_id = aws_security_group.emr_service.id
  security_group_id        = aws_security_group.emr_slave.id
  description              = "Allow traffic from Service to EMR slave"
}

# Ensure VPC CIDR block access to the service security group
resource "aws_security_group_rule" "vpc_to_service" {
  type              = "ingress"
  from_port         = 9443
  to_port           = 9443
  protocol          = "tcp"
  cidr_blocks       = [aws_vpc.main.cidr_block]
  security_group_id = aws_security_group.emr_service.id
  description       = "Allow VPC CIDR traffic to service access security group"
}