module "repo" {
  source = "git::https://github.com/chaotic-ground/terraform-github-chaotic-repository?ref=v1.0.1"

  name        = "amber-docs-action"
  description = "Writes the public API of an Amber library into its README with amber docs"
  topics      = ["amber", "amber-lang", "github-actions"]
  required_checks = [
    "actionlint",
    "no-long-comments",
    "repository-only",
    "rumdl",
    "semantic-pull-request",
    "taplo",
    "test",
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
  for_each = var.github_actions ? {} : { alerts = 0 }
  id       = "amber-docs-action"
  to       = module.repo.github_repository_vulnerability_alerts.this[each.value]
}
import {
  id = "amber-docs-action:30169034"
  to = module.repo.github_repository_ruleset.default
}
