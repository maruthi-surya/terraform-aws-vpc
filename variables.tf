variable "vpc_cidr" {
    type = string
    description = "Please provide VPC cidr"
    
}

variable "project_name" {
    type = string
}

variable "environment_name" {
    type = string
}

variable "vpc_tags" {
    type = map
    default = {}
  
}

variable "igw_tags" {
    type  = map
    default = {}
  
}

variable "public_subnet_cidrs" {
    type = list
}

variable "public_subnet_tags" {
    type = map
    default = {}
  
}

variable "private_subnet_cidrs" {
    type = list
}

variable "private_subnet_tags" {
    type = map
    default = {}
  
}

variable "database_subnet_cidrs" {
    type = list
}

variable "database_subnet_tags" {
    type = map
    default = {}
  
}

variable "public_rt_tags" {
    type  = map
    default = {}
  
}

variable "private_rt_tags" {
    type  = map
    default = {}
  
}

variable "database_rt_tags" {
    type  = map
    default = {}
  
}

variable "eip_nat_tags" {
    type  = map
    default = {}
  
}

variable "nat_gw_tags" {
    type  = map
    default = {}
  
}

variable "vpc_peering_tags" {
    type  = map
    default = {}
  
}

variable "is_vpc_peering_required" {
    type  = bool
    default = true
  
}