resource "aws_wafv2_web_acl" "name" {
  name = var.waf_name
  description = "a regional waf setup"
  scope = "REGIONAL" ## Fixed as regional as this is a regional WAF setup

  default_action {
    allow {}
  }

  dynamic "rule" {
    for_each = var.waf-rulebook
    content {
      name = rule.key
      priority = rule.value

      override_action {
        none {}
      }

      statement {
        managed_rule_group_statement {
          name = rule.key
          vendor_name = "AWS"
        }
      }

    visibility_config { ## One for each rule inside the rulebook
        cloudwatch_metrics_enabled = true
        metric_name = rule.key
        sampled_requests_enabled = true
      }
    }
  }
  visibility_config { ## One for the entire WAF setup
        cloudwatch_metrics_enabled = true
        metric_name = var.waf_name
        sampled_requests_enabled = true
    }
}

resource "aws_wafv2_web_acl_association" "waf-association" {
  resource_arn = var.resource-arn
  web_acl_arn = aws_wafv2_web_acl.name.arn
}