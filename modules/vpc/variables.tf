variable "name" {
  type = string
}

variable "vpc_cidr" {
  type = string
}

variable "public_subnets" {
  description = "Map of availability zone => CIDR"
  type        = map(string)
}

variable "private_subnets" {
  description = "Map of availability zone => CIDR"
  type        = map(string)
  default     = {}
}
