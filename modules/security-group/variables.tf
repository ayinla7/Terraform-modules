variable "name" {
  type = string
}

variable "description" {
  type    = string
  default = "Managed by Terraform"
}

variable "vpc_id" {
  type = string
}

variable "ingress_rules" {
  description = "Map of rule name => rule"
  type = map(object({
    port     = number
    cidr     = string
    protocol = optional(string, "tcp")
  }))
  default = {}
}
