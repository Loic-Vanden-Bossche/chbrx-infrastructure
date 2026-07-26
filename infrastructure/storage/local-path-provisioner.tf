locals {
  local_path_storage_classes = {
    local-path      = "/opt/local-path-provisioner"
    local-path-hdd1 = "/mnt/HDD1"
    local-path-hdd2 = "/mnt/HDD2"
    local-path-hdd3 = "/mnt/HDD3"
    local-path-hdd4 = "/mnt/HDD4"
  }
}

resource "kubernetes_service_account_v1" "local_path_provisioner" {
  metadata {
    name      = "local-path-provisioner-service-account"
    namespace = kubernetes_namespace_v1.storage.metadata[0].name
  }
}

resource "kubernetes_role_v1" "local_path_provisioner" {
  metadata {
    name      = "local-path-provisioner-role"
    namespace = kubernetes_namespace_v1.storage.metadata[0].name
  }

  rule {
    api_groups = [""]
    resources  = ["pods"]
    verbs      = ["get", "list", "watch", "create", "patch", "update", "delete"]
  }
}

resource "kubernetes_cluster_role_v1" "local_path_provisioner" {
  metadata {
    name = "local-path-provisioner-role"
  }

  rule {
    api_groups = [""]
    resources  = ["nodes", "persistentvolumeclaims", "configmaps", "pods", "pods/log"]
    verbs      = ["get", "list", "watch"]
  }

  rule {
    api_groups = [""]
    resources  = ["persistentvolumes"]
    verbs      = ["get", "list", "watch", "create", "patch", "update", "delete"]
  }

  rule {
    api_groups = [""]
    resources  = ["events"]
    verbs      = ["create", "patch"]
  }

  rule {
    api_groups = ["storage.k8s.io"]
    resources  = ["storageclasses"]
    verbs      = ["get", "list", "watch"]
  }
}

resource "kubernetes_role_binding_v1" "local_path_provisioner" {
  metadata {
    name      = "local-path-provisioner-bind"
    namespace = kubernetes_namespace_v1.storage.metadata[0].name
  }

  role_ref {
    api_group = "rbac.authorization.k8s.io"
    kind      = "Role"
    name      = kubernetes_role_v1.local_path_provisioner.metadata[0].name
  }

  subject {
    kind      = "ServiceAccount"
    name      = kubernetes_service_account_v1.local_path_provisioner.metadata[0].name
    namespace = kubernetes_namespace_v1.storage.metadata[0].name
  }
}

resource "kubernetes_cluster_role_binding_v1" "local_path_provisioner" {
  metadata {
    name = "local-path-provisioner-bind"
  }

  role_ref {
    api_group = "rbac.authorization.k8s.io"
    kind      = "ClusterRole"
    name      = kubernetes_cluster_role_v1.local_path_provisioner.metadata[0].name
  }

  subject {
    kind      = "ServiceAccount"
    name      = kubernetes_service_account_v1.local_path_provisioner.metadata[0].name
    namespace = kubernetes_namespace_v1.storage.metadata[0].name
  }
}

resource "kubernetes_config_map_v1" "local_path_provisioner" {
  metadata {
    name      = "local-path-config"
    namespace = kubernetes_namespace_v1.storage.metadata[0].name
  }

  data = {
    "config.json" = jsonencode({
      nodePathMap = []
      storageClassConfigs = {
        for storage_class, path in local.local_path_storage_classes :
        storage_class => {
          nodePathMap = [
            {
              node  = "DEFAULT_PATH_FOR_NON_LISTED_NODES"
              paths = [path]
            }
          ]
        }
      }
    })
    setup            = <<-EOT
      #!/bin/sh
      set -eu
      mkdir -m 0777 -p "$VOL_DIR"
    EOT
    teardown         = <<-EOT
      #!/bin/sh
      set -eu
      rm -rf "$VOL_DIR"
    EOT
    "helperPod.yaml" = <<-EOT
      apiVersion: v1
      kind: Pod
      metadata:
        name: helper-pod
      spec:
        priorityClassName: system-node-critical
        tolerations:
          - key: node.kubernetes.io/disk-pressure
            operator: Exists
            effect: NoSchedule
        containers:
          - name: helper-pod
            image: docker.io/library/busybox:1.37.0
            imagePullPolicy: IfNotPresent
    EOT
  }
}

resource "kubernetes_deployment_v1" "local_path_provisioner" {
  metadata {
    name      = "local-path-provisioner"
    namespace = kubernetes_namespace_v1.storage.metadata[0].name
  }

  spec {
    replicas = 1

    selector {
      match_labels = {
        app = "local-path-provisioner"
      }
    }

    template {
      metadata {
        labels = {
          app = "local-path-provisioner"
        }
      }

      spec {
        service_account_name = kubernetes_service_account_v1.local_path_provisioner.metadata[0].name

        container {
          name              = "local-path-provisioner"
          image             = "docker.io/rancher/local-path-provisioner:v0.0.36"
          image_pull_policy = "IfNotPresent"
          command = [
            "local-path-provisioner",
            "--debug",
            "start",
            "--config",
            "/etc/config/config.json"
          ]

          env {
            name = "POD_NAMESPACE"
            value_from {
              field_ref {
                field_path = "metadata.namespace"
              }
            }
          }

          env {
            name  = "CONFIG_MOUNT_PATH"
            value = "/etc/config/"
          }

          volume_mount {
            name       = "config-volume"
            mount_path = "/etc/config/"
          }
        }

        volume {
          name = "config-volume"
          config_map {
            name = kubernetes_config_map_v1.local_path_provisioner.metadata[0].name
          }
        }
      }
    }
  }
}

resource "kubernetes_storage_class_v1" "local_path" {
  metadata {
    name = "local-path"
    annotations = {
      "storageclass.kubernetes.io/is-default-class" = "true"
      "defaultVolumeType"                           = "hostPath"
    }
  }

  storage_provisioner = "rancher.io/local-path"
  reclaim_policy      = "Delete"
  volume_binding_mode = "WaitForFirstConsumer"
}

resource "kubernetes_storage_class_v1" "local_path_hdd" {
  for_each = {
    for storage_class, path in local.local_path_storage_classes :
    storage_class => path if storage_class != "local-path"
  }

  metadata {
    name = each.key
    annotations = {
      "defaultVolumeType" = "hostPath"
    }
  }

  storage_provisioner = "rancher.io/local-path"
  reclaim_policy      = "Delete"
  volume_binding_mode = "WaitForFirstConsumer"

  parameters = {
    nodePath = each.value
  }
}
