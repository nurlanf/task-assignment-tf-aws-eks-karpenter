include "root" {
  path   = find_in_parent_folders("root.hcl")
  expose = true
}

include "helm_providers" {
  path = find_in_parent_folders("providers.hcl")
}

terraform {
  source = "${get_repo_root()}/modules/charts/cluster_addons"
}

dependency "eks" {
  config_path = "../cluster"
  mock_outputs = {
    cluster_name                       = "cluster-name"
    cluster_endpoint                   = "https://example.com/eks"
    cluster_certificate_authority_data = "LS0tLS1CRUdJTiBDRVJUSUZJQ0FURS0tLS0tCk1JSURDekNDQWZPZ0F3SUJBZ0lVTXdrUzk3SHhtMmxaK3FkdGYrWVFhWHNkTDNvd0RRWUpLb1pJaHZjTkFRRUwKQlFBd0ZURVRNQkVHQTFVRUF3d0thM1ZpWlhKdVpYUmxjekFlRncweU5UQTBNRGt4TWpBM05UaGFGdzB6TlRBMApNRGN4TWpBM05UaGFNQlV4RXpBUkJnTlZCQU1NQ210MVltVnlibVYwWlhNd2dnRWlNQTBHQ1NxR1NJYjNEUUVCCkFRVUFBNElCRHdBd2dnRUtBb0lCQVFEZmIzdGtSZXg0TjZicFhsdUhFRk44dldRUXZKZTY2dk9UbjVxTVIvVEEKTlNjdkttbzhlbGk3cUZESllBOXlONCt6QVhJVjdIUWZ6TDRUaHdqV2JScUFsdFVZRlVvOXJLSytWd0pUdTRNOQp2NlMzdWd4ZVAvWXJtVmREbGNhcDJXd1gwM3hFNXlYdU1PSjBzWXZ3UzNjTStDUmVJaGtqdEgvaGQ1NHUzbVZMCjhrU1RHVUc5YUZpUTkzT3RrTEdVY2lScTBZYUgvQllCNzdUdG5wNlBRRmdBYy9TSGJuQWFKallTVlFWaEYyaEMKV1JSc2ZtQXJ4c0llYXg5TS9qQ05vQXRnYmRUVlpQLzVPUFlBMjNzZlFwTHFPSjY1K1U4SXJrSTIySXZkRE9reQpRNGdBN3JjUkdld2ZXTXhHR29wQ2c2ZlZUV2hBalArQ0JLaEhrT0IwT3M5bEFnTUJBQUdqVXpCUk1CMEdBMVVkCkRnUVdCQlNtNXp5dlJUMVZOWkdoemMwQVd4MkZ4U0pBMXpBZkJnTlZIU01FR0RBV2dCU201enl2UlQxVk5aR2gKemMwQVd4MkZ4U0pBMXpBUEJnTlZIUk1CQWY4RUJUQURBUUgvTUEwR0NTcUdTSWIzRFFFQkN3VUFBNElCQVFEZgpMTWNYcEltTHEzRHRnNnZwcG10QkJVWjRtV1F1R3BucERrTmJaWExDVlNRZXUrc2JtanNycVBWRmF4L1JZSnd2CnlVT3M0Sm1IbXM2MTIrVFhESHkrWlRzK1p3WDhlbDdKZU5iZG13bTUzS251c1VXYmFIQmJ3N3hRUWRNMTFWVlkKcWJTMFRMTkV1T0tNYWtxUllQMFdKK2xwNzdFS2pVdE1CMDJWUU4rUnh0YVdoV1JyOXhCTVkzSktka0YvS0ZtZQptYUd5VmJadW1oWnlVcWgwR1Z4ODFaYnl5b0JabW15b1FDNkJ4T09pREJxaHlNQ1pIS2liUk1tYXY5K1IwdStHCjlxTUNiMjlucThUMnNuK1ExNWxiYWN1NVVvUHVhcjE0bEl3VFNhTDJveTJKMmRkbVAwNUZVZ0JCajdhTWEzRlAKQXhKVGMybUo1QjlCQVE4L1JGcFUKLS0tLS1FTkQgQ0VSVElGSUNBVEUtLS0tLQo="
  }
}

locals {
  account_name            = include.root.locals.account_name
  aws_tags                = include.root.locals.aws_tags
  region                  = include.root.locals.aws_region
  system_node_selectors   = include.root.locals.environment_vars.locals.system_node_selectors
  system_node_tolerations = include.root.locals.environment_vars.locals.system_node_tolerations
}

inputs = {
  region           = local.region
  cluster_name     = dependency.eks.outputs.cluster_name
  cluster_endpoint = dependency.eks.outputs.cluster_endpoint

  # Karpenter
  karpenter_enabled       = true
  karpenter_namespace     = "karpenter"
  karpenter_tolerations   = local.core_services_tolerations
  karpenter_node_selector = local.core_services_node_selector
}
