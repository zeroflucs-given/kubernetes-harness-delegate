variable "create_namespace" {
  description = "Create namespace if it does not exist"
  type        = bool
  default     = true
}

variable "helm_repository" {
  description = "The Helm repository to use."
  type        = string
  default     = "https://app.harness.io/storage/harness-download/delegate-helm-chart/"
}

variable "namespace" {
  description = "The namespace to deploy the Harness delegate to."
  type        = string
  default     = "harness-delegate-ng"
}

variable "delegate_image" {
  description = "The image of delegate."
  type        = string
  default     = ""
}

variable "delegate_name" {
  description = "The name of the Harness delegate."
  type        = string
  // default     = "harness-delegate"
}

variable "account_id" {
  description = "The account ID to use for the Harness delegate."
  type        = string
}

variable "delegate_token" {
  description = "The account secret to use for the Harness delegate."
  type        = string
  // sensitive = true
}

variable "manager_endpoint" {
  description = "The endpoint of Harness Manager."
  type        = string
}

variable "deploy_mode" {
  description = "Delegate deploy_mode, options are 'KUBERNETES', 'KUBERNETES_ONPREM', 'ONPREM'."
  type        = string
  default     = "KUBERNETES"
}

variable "next_gen" {
  description = "Is next gen or first gen delegate."
  type        = bool
  default     = true
}

variable "replicas" {
  description = "replica count of delegates."
  type        = number
  default     = 1
}

variable "upgrader_enabled" {
  description = "Is upgrader enabled. If true, delegate_image is only used on first install"
  type        = bool
  default     = true
}

variable "mtls_secret_name" {
  description = "The name of the mTLS secret."
  type        = string
  default     = ""
}

variable "proxy_user" {
  description = "The proxy user to use for the Harness delegate."
  type        = string
  // sensitive = true
  default = ""
}

variable "proxy_password" {
  description = "The proxy password to use for the Harness delegate."
  type        = string
  // sensitive = true
  default = ""
}

variable "proxy_host" {
  description = "The proxy host."
  type        = string
  default     = ""
}

variable "proxy_port" {
  description = "The port of the proxy"
  type        = string
  default     = ""
}

variable "proxy_scheme" {
  description = "The proxy user to use for the Harness delegate."
  type        = string
  default     = ""
}

variable "no_proxy" {
  description = "Enter a comma-separated list of suffixes that do not need the proxy. For example, .company.com,hostname,etc. Do not use leading wildcards."
  type        = string
  default     = ""
}

variable "init_script" {
  description = "Init Script"
  type        = string
  default     = ""
}

variable "values" {
  description = "Additional values to pass to the helm chart. Values will be merged, in order, as Helm does with multiple -f options"
  type        = string
  default     = ""
}

variable "service_account" {
  description = "Service account configuration for the delegate pod"
  type = object({
    create      = optional(bool, true)
    name        = optional(string, "")
    annotations = optional(map(string), {})
  })
  default = {}
}

variable "image_pull_secret" {
  description = "Name of the Kubernetes secret to use for pulling the delegate image"
  type        = string
  default     = ""
}

variable "upgrader_image_pull_secret" {
  description = "Name of the Kubernetes secret to use for pulling the upgrader image"
  type        = string
  default     = ""
}

variable "timeout" {
  description = "Time in seconds to wait for the Helm release"
  type        = number
  default     = 300
}

variable "upgrader_image" {
  description = "Upgrader image. Empty uses the chart default"
  type        = string
  default     = ""
}

variable "upgrader_registry_mirror" {
  description = "Registry the upgrader pulls new delegate images from, e.g. public.ecr.aws/harness. Empty uses the chart default"
  type        = string
  default     = ""
}

variable "pdb_max_unavailable" {
  description = "maxUnavailable of a PodDisruptionBudget for the delegate pods. Null creates no PodDisruptionBudget"
  type        = number
  default     = null
}
