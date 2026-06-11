terraform {
  required_providers {
    kubernetes = {
      source  = "hashicorp/kubernetes"
      version = "3.1.0"
    }
    helm = {
      source  = "hashicorp/helm"
      version = "3.1.1"
    }
  }
}

provider "kubernetes" {
  config_path    = var.kubernetes_config_path != "" ? var.kubernetes_config_path : null
  config_context = var.Kubernetes_config_context != "" ? var.Kubernetes_config_context : null
}

provider "helm" {
  kubernetes = {
    config_path    = var.kubernetes_config_path != "" ? var.kubernetes_config_path : null
    config_context = var.Kubernetes_config_context != "" ? var.Kubernetes_config_context : null
  }
}
