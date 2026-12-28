variable "region" {
  description = "AWS region"
  type        = string
  default     = "ap-south-1"
}

variable "name" {
  description = "Name of the EKS cluster and its VPC"
  type        = string
  default     = "product-eks"
}

variable "kubernetes_version" {
  description = "EKS Kubernetes version"
  type        = string
  default     = "1.37"
}

variable "instance_type" {
  description = "Worker node type"
  type        = string
  default     = "t3.large" # SonarQube and Nexus need the memory
}

variable "admin_cidrs" {
  description = "Public IP ranges that may reach the Kubernetes API, for example [\"203.0.113.10/32\"]"
  type        = list(string)

  validation {
    condition     = length(var.admin_cidrs) > 0 && !contains(var.admin_cidrs, "0.0.0.0/0")
    error_message = "Give your own IP address, not 0.0.0.0/0."
  }
}
