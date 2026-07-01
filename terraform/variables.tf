variable "region" {
  description = "AWS region to deploy into"
  type        = string
  default     = "ap-south-1"
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t2.micro"
}

variable "key_name" {
  description = "Name of an existing EC2 key pair to use for SSH access"
  type        = string
  default     = "aws"
}

variable "app_port" {
  description = "Port the addressbook app (Jetty) listens on"
  type        = number
  default     = 8080
}
