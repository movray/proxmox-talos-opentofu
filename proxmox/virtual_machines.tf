resource "proxmox_vm_qemu" "kubernetes_control_plane" {
  depends_on  = [proxmox_storage_iso.talos_linux_iso_image]
  for_each    = var.node_data.controlplanes
  name        = format("%s-kubernetes-control-plane-%s", var.cluster_name, index(keys(var.node_data.controlplanes), each.key))
  description = "Kubernetes Control Plane"
  target_node = var.proxmox_target_node
  agent       = 1
  vm_state    = "running"
  memory      = var.controlplane_memory
  boot        = "order=virtio0;ide2"
  nameserver  = var.domain_name_server

  cpu {
    cores = var.controlplane_cores
  }

  vga {
    type = "std"
  }

  disk {
    slot    = "ide0"
    type    = "cloudinit"
    storage = var.proxmox_storage_device
  }

  disk {
    slot = "ide2"
    type = "cdrom"
    iso  = "local:iso/${var.talos_linux_iso_image_filename}"
  }

  disk {
    slot    = "virtio0"
    type    = "disk"
    storage = var.proxmox_storage_device
    size    = var.controlplane_disk_size
    discard = true
  }

  network {
    id     = 0
    model  = "virtio"
    bridge = var.proxmox_network_bridge
    tag    = var.vlan_tag
  }

  # Cloud init setup
  os_type   = "cloud-init"
  ipconfig0 = "ip=${each.key}/${split("/", var.network)[1]},gw=${var.network_gateway}"
}


resource "proxmox_vm_qemu" "kubernetes_worker" {
  depends_on  = [proxmox_storage_iso.talos_linux_iso_image]
  for_each    = var.node_data.workers
  name        = format("%s-kubernetes-worker-%s", var.cluster_name, index(keys(var.node_data.workers), each.key))
  description = "Kubernetes Worker Node"
  target_node = var.proxmox_target_node
  agent       = 1
  vm_state    = "running"
  memory      = var.worker_memory
  boot        = "order=virtio0;ide2"
  nameserver  = var.domain_name_server

  cpu {
    cores = var.worker_cores
  }

  vga {
    type = "std"
  }

  disk {
    slot    = "ide0"
    type    = "cloudinit"
    storage = var.proxmox_storage_device
  }

  disk {
    slot = "ide2"
    type = "cdrom"
    iso  = "local:iso/${var.talos_linux_iso_image_filename}"
  }

  disk {
    slot    = "virtio0"
    type    = "disk"
    storage = var.proxmox_storage_device
    size    = var.worker_disk_size
    discard = true
  }

  network {
    id     = 0
    model  = "virtio"
    bridge = var.proxmox_network_bridge
    tag    = var.vlan_tag
  }

  # Cloud init setup
  os_type   = "cloud-init"
  ipconfig0 = "ip=${each.key}/${split("/", var.network)[1]},gw=${var.network_gateway}"
}
