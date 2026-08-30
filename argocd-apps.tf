# These are what actually make this GitOps: Argo CD (installed in
# cluster-addons.tf) watches these two Applications and reconciles the
# cluster to match whatever's committed on the given branch/path — nothing
# here runs `kubectl apply`, Argo CD's own controller loop does that.

resource "kubernetes_manifest" "argocd_app_staging" {
  manifest = {
    apiVersion = "argoproj.io/v1alpha1"
    kind       = "Application"
    metadata = {
      name      = "app-staging"
      namespace = "argocd"
    }
    spec = {
      project = "default"
      source = {
        repoURL        = "https://github.com/${var.github_org}/${var.app_repo_name}.git"
        targetRevision = "staging" # long-lived branch; CI resets it from main + bumps the image tag on each release/*|bug/* deploy
        path           = "helm/app-chart"
        helm = {
          valueFiles = ["values.yaml", "values-staging.yaml"]
        }
      }
      destination = {
        server    = "https://kubernetes.default.svc"
        namespace = kubernetes_namespace.app["staging"].metadata[0].name
      }
      syncPolicy = {
        automated = {
          prune    = true
          selfHeal = true
        }
      }
    }
  }

  depends_on = [helm_release.argocd]
}

resource "kubernetes_manifest" "argocd_app_production" {
  manifest = {
    apiVersion = "argoproj.io/v1alpha1"
    kind       = "Application"
    metadata = {
      name      = "app-production"
      namespace = "argocd"
    }
    spec = {
      project = "default"
      source = {
        repoURL        = "https://github.com/${var.github_org}/${var.app_repo_name}.git"
        targetRevision = "main"
        path           = "helm/app-chart"
        helm = {
          valueFiles = ["values.yaml", "values-production.yaml"]
        }
      }
      destination = {
        server    = "https://kubernetes.default.svc"
        namespace = kubernetes_namespace.app["production"].metadata[0].name
      }
      syncPolicy = {
        automated = {
          prune    = true
          selfHeal = true
        }
      }
    }
  }

  depends_on = [helm_release.argocd]
}
