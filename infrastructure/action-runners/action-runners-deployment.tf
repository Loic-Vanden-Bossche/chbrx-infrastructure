resource "helm_release" "chbrx_runner" {
  depends_on = [helm_release.arc]

  name             = "chbrx-runner"
  namespace        = kubernetes_namespace_v1.actions_runner.metadata[0].name
  create_namespace = false

  repository = "oci://ghcr.io/actions/actions-runner-controller-charts"
  chart      = "gha-runner-scale-set"
  version    = "0.14.2"

  values = [
    yamlencode({
      githubConfigUrl = "https://github.com/${var.repository_name}"
      githubConfigSecret = {
        github_token = var.github_pat
      }
      runnerScaleSetName = "chbrx-runner"
      minRunners         = 1
      maxRunners         = 5
      containerMode = {
        type = "dind"
      }
      template = {
        spec = {
          imagePullSecrets = [
            {
              name = kubernetes_secret_v1.runner_image_pull.metadata[0].name
            }
          ]
          containers = [
            {
              name            = "runner"
              image           = var.image
              imagePullPolicy = "IfNotPresent"
              command         = ["/home/runner/run.sh"]
            }
          ]
        }
      }
    })
  ]
}
