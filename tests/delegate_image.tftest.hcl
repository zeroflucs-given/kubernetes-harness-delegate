mock_provider "helm" {}
mock_provider "kubernetes" {}

variables {
  account_id       = "account"
  delegate_token   = "token"
  delegate_name    = "release"
  manager_endpoint = "https://app.harness.io/gratis"
  delegate_image   = "harness/delegate:1.0.0"
  values           = "delegateName: delegate"
}

run "running_image" {
  command = plan

  override_data {
    target = data.kubernetes_resources.delegate[0]
    values = {
      objects = [{
        spec = { template = { spec = { containers = [{ name = "delegate", image = "harness/delegate:2.0.0" }] } } }
      }]
    }
  }

  assert {
    condition     = data.kubernetes_resources.delegate[0].field_selector == "metadata.name=delegate"
    error_message = "wrong deployment name"
  }

  assert {
    condition     = yamldecode(output.values).delegateDockerImage == "harness/delegate:2.0.0"
    error_message = "running image not used"
  }
}

run "first_install" {
  command = plan

  override_data {
    target = data.kubernetes_resources.delegate[0]
    values = { objects = [] }
  }

  assert {
    condition     = yamldecode(output.values).delegateDockerImage == "harness/delegate:1.0.0"
    error_message = "delegate_image not used"
  }
}

run "upgrader_disabled" {
  command = plan

  variables {
    upgrader_enabled = false
  }

  assert {
    condition     = yamldecode(output.values).delegateDockerImage == "harness/delegate:1.0.0"
    error_message = "delegate_image not used"
  }
}

run "timeout" {
  command = plan

  variables {
    timeout = 900
  }

  assert {
    condition     = helm_release.delegate.timeout == 900
    error_message = "timeout not used"
  }
}

run "upgrader_mirror" {
  command = plan

  variables {
    upgrader_image           = "docker.io/harness/upgrader:latest"
    upgrader_registry_mirror = "public.ecr.aws/harness"
  }

  assert {
    condition     = yamldecode(output.values).upgrader.upgraderDockerImage == "docker.io/harness/upgrader:latest"
    error_message = "upgrader_image not used"
  }

  assert {
    condition     = yamldecode(output.values).upgrader.registryMirror == "public.ecr.aws/harness"
    error_message = "upgrader_registry_mirror not used"
  }
}

run "upgrader_defaults" {
  command = plan

  assert {
    condition     = !contains(keys(yamldecode(output.values).upgrader), "upgraderDockerImage") && !contains(keys(yamldecode(output.values).upgrader), "registryMirror")
    error_message = "chart defaults overridden"
  }
}

run "pdb" {
  command = plan

  variables {
    replicas            = 3
    pdb_max_unavailable = 1
  }

  assert {
    condition     = kubernetes_pod_disruption_budget_v1.delegate[0].spec[0].max_unavailable == "1"
    error_message = "pdb_max_unavailable not used"
  }

  assert {
    condition     = kubernetes_pod_disruption_budget_v1.delegate[0].metadata[0].name == "delegate-pdb"
    error_message = "wrong PodDisruptionBudget name"
  }

  assert {
    condition     = kubernetes_pod_disruption_budget_v1.delegate[0].spec[0].selector[0].match_labels["app.kubernetes.io/name"] == "delegate" && kubernetes_pod_disruption_budget_v1.delegate[0].spec[0].selector[0].match_labels["app.kubernetes.io/instance"] == "release"
    error_message = "PodDisruptionBudget does not select the chart's pod labels"
  }
}

run "no_pdb" {
  command = plan

  assert {
    condition     = length(kubernetes_pod_disruption_budget_v1.delegate) == 0
    error_message = "PodDisruptionBudget created without pdb_max_unavailable"
  }
}
