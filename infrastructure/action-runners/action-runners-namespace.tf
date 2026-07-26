resource "kubernetes_namespace_v1" "actions_runner_system" {
  metadata {
    name = "actions-runner-system"
  }
}

resource "kubernetes_namespace_v1" "actions_runner" {
  metadata {
    name = "actions-runner"
  }
}
