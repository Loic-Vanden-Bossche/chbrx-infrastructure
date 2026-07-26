resource "helm_release" "cilium" {
  name       = "cilium"
  namespace  = "kube-system"
  repository = "https://helm.cilium.io/"
  chart      = "cilium"
  version    = "1.19.6"

  create_namespace = true

  values = [
    yamlencode({
      kubeProxyReplacement = true
      rollOutCiliumPods    = true
      ipam = {
        mode = "cluster-pool"
        operator = {
          clusterPoolIPv4PodCIDRList = ["10.0.0.0/16"]
          clusterPoolIPv4MaskSize    = 24
        }
      }
      operator = {
        replicas    = 1
        rollOutPods = true
      }
      k8sServiceHost = var.node_address
      k8sServicePort = 6443

      ipv4NativeRoutingCIDR = "10.0.0.0/16"

      routingMode = "native"

      loadBalancer = {
        enabled = true
        mode    = "dsr"
      }

      hostServices = {
        enabled = true
      }

      masquerade = false

      nodePort = {
        enabled = true
      }

      healthChecking = true

      mtu = 1450
    })
  ]
}
