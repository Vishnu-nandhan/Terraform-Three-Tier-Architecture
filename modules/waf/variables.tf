variable "waf_name" {
  type = string
  default = "simple-waf"
}

variable "waf-rulebook" {
  type = map(number)
  default = {
    "AWSManagedRulesCommonRuleSet" = 10
    "AWSManagedRulesSQLiRuleSet" = 20
    "AWSManagedRulesKnownBadInputsRuleSet" = 30
  }
}

variable "resource-arn" {
  type = string
}