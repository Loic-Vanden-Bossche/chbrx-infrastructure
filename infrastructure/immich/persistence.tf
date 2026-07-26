resource "kubernetes_storage_class_v1" "protected" {
  metadata {
    name = "immich-protected"
    labels = {
      "app.kubernetes.io/name"   = "immich"
      "chbrx.com/protected-data" = "true"
    }
  }

  storage_provisioner = "kubernetes.io/no-provisioner"
  reclaim_policy      = "Retain"
  volume_binding_mode = "Immediate"
}

resource "kubernetes_persistent_volume_v1" "library" {
  lifecycle {
    prevent_destroy = true
  }

  metadata {
    name = "immich-library"
    labels = {
      "app.kubernetes.io/name"      = "immich"
      "app.kubernetes.io/component" = "library"
      "chbrx.com/protected-data"    = "true"
    }
  }

  spec {
    capacity = {
      storage = "1Ti"
    }
    access_modes                     = ["ReadWriteOnce"]
    persistent_volume_reclaim_policy = "Retain"
    storage_class_name               = kubernetes_storage_class_v1.protected.metadata[0].name

    persistent_volume_source {
      host_path {
        path = "/mnt/HDD4/immich/library"
        type = "DirectoryOrCreate"
      }
    }
  }
}

resource "kubernetes_persistent_volume_claim_v1" "library" {
  lifecycle {
    prevent_destroy = true
  }

  metadata {
    name      = "immich-library"
    namespace = kubernetes_namespace_v1.immich.metadata[0].name
    labels = {
      "app.kubernetes.io/name"   = "immich"
      "chbrx.com/protected-data" = "true"
    }
  }

  spec {
    access_modes       = ["ReadWriteOnce"]
    storage_class_name = kubernetes_storage_class_v1.protected.metadata[0].name
    volume_name        = kubernetes_persistent_volume_v1.library.metadata[0].name

    resources {
      requests = {
        storage = "1Ti"
      }
    }
  }
}

resource "kubernetes_persistent_volume_v1" "database" {
  lifecycle {
    prevent_destroy = true
  }

  metadata {
    name = "immich-postgres"
    labels = {
      "app.kubernetes.io/name"      = "immich"
      "app.kubernetes.io/component" = "database"
      "chbrx.com/protected-data"    = "true"
    }
  }

  spec {
    capacity = {
      storage = "100Gi"
    }
    access_modes                     = ["ReadWriteOnce"]
    persistent_volume_reclaim_policy = "Retain"
    storage_class_name               = kubernetes_storage_class_v1.protected.metadata[0].name

    persistent_volume_source {
      host_path {
        path = "/mnt/HDD4/immich/postgres"
        type = "DirectoryOrCreate"
      }
    }
  }
}

resource "kubernetes_persistent_volume_claim_v1" "database" {
  lifecycle {
    prevent_destroy = true
  }

  metadata {
    name      = "immich-postgres"
    namespace = kubernetes_namespace_v1.immich.metadata[0].name
    labels = {
      "app.kubernetes.io/name"   = "immich"
      "chbrx.com/protected-data" = "true"
    }
  }

  spec {
    access_modes       = ["ReadWriteOnce"]
    storage_class_name = kubernetes_storage_class_v1.protected.metadata[0].name
    volume_name        = kubernetes_persistent_volume_v1.database.metadata[0].name

    resources {
      requests = {
        storage = "100Gi"
      }
    }
  }
}
