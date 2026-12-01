terraform {
  required_providers {
    random = {
      source = "hashicorp/random"
    }
    tls = {
      source = "hashicorp/tls"
    }
    time = {
      source = "hashicorp/time"
    }
  }
}

variable "name" {
  type = string
}

variable "vpc_id" {
  type = string
}

module "naming" {
  source = "../naming"

  name = var.name
}

module "context" {
  source  = "cloudposse/label/null"
  version = "0.25.0"

  namespace = "acme"
  name      = module.naming.service_name
}

resource "random_pet" "suffix" {
  length = 2
}

resource "tls_private_key" "deploy" {
  algorithm = "ED25519"
}

resource "time_rotating" "key_rotation" {
  rotation_days = 30
}

output "id" {
  value = "${module.context.id}-${random_pet.suffix.id}"
}
