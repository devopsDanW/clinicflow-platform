resource "aws_security_group" "public_alb" {
    name_prefix = "clinicflow-${var.env_name}-public-alb-"
    vpc_id = var.vpc_id

    ingress {
        description = "HTTP from the internet"
        from_port = 80
        to_port = 80
        protocol = "tcp"
        cidr_blocks = [ "0.0.0.0/0" ]
    }

    egress {
        from_port = 0
        to_port = 0
        protocol = "-1"
        cidr_blocks = ["0.0.0.0/0"]
    }

    tags = {
        Name = "clinicflow-${var.env_name}-public-alb-sg"
    }
}

resource "aws_security_group" "web" {
    name_prefix = "clinicflow-${var.env_name}-web-"
    vpc_id = var.vpc_id

    ingress {
        description = "8080 from the public ALB only"
        from_port = 8080
        to_port = 8080
        protocol = "tcp"
        security_groups = [ aws_security_group.public_alb.id ]
    }

    egress {
        from_port = 0
        to_port = 0
        protocol = "-1"
        cidr_blocks = [ "0.0.0.0/0" ]
    }

    tags = {
        Name = "clinicflow-${var.env_name}-web-sg"
    }
}

resource "aws_security_group" "internal_alb" {
    name_prefix = "clinicflow-${var.env_name}-internal-alb-"
    vpc_id = var.vpc_id

    ingress {
        description = "80 from web tier only"
        from_port = 80
        to_port = 80
        protocol = "tcp"
        security_groups = [ aws_security_group.web.id ]
    }

    egress {
        from_port = 0
        to_port = 0
        protocol = "-1"
        cidr_blocks = [ "0.0.0.0/0" ]
    }

    tags = {
        Name = "clinicflow-${var.env_name}-internal-alb-sg"
    }
}

resource "aws_security_group" "api" {
    name_prefix = "clinicflow-${var.env_name}-api-"
    vpc_id = var.vpc_id

    ingress {
        description = "5000 from internal ALB only"
        from_port = 5000
        to_port = 5000
        protocol = "tcp"
        security_groups = [ aws_security_group.internal_alb.id ]
    }

    egress {
        from_port = 0
        to_port = 0
        protocol = "-1"
        cidr_blocks = [ "0.0.0.0/0" ]
    }

    tags = {
        Name = "clinicflow-${var.env_name}-api-sg"
    }
}

resource "aws_security_group" "db" {
    name_prefix = "clinicflow-${var.env_name}-db-"
    vpc_id = var.vpc_id

    ingress {
        description = "3306 from api tier only"
        from_port = 3306
        to_port = 3306
        protocol = "tcp"
        security_groups = [ aws_security_group.api.id ]
    }

    tags = {
        Name = "clinicflow-${var.env_name}-db-sg"
    }
}