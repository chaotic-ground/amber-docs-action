module "repo" {
  source = "git::https://github.com/chaotic-ground/terraform-github-chaotic-repository?ref=v1.0.0"

  name        = "amber-docs-action"
  description = ""
  required_checks = [
    "actionlint",
    "no-long-comments",
    "repository-only",
    "rumdl",
    "semantic-pull-request",
    "taplo",
    "typos",
    "yamllint",
    "zizmor",
  ]
  github_actions = var.github_actions
}

import {
  id = "amber-docs-action"
  to = module.repo.github_repository.this
}
import {
  id = "amber-docs-action:30124335"
  to = module.repo.github_repository_ruleset.default
}
import {
  for_each = var.github_actions ? {} : { alerts = 0 }
  id       = "amber-docs-action"
  to       = module.repo.github_repository_vulnerability_alerts.this[each.value]
}
