resource "aws_wafv2_web_acl" "front_end" {
  name        = "${local.prefix}-front-end"
  description = "Web ACL for front-end application"
  scope       = "CLOUDFRONT"
  provider    = aws.us_east_1

  default_action {
    dynamic "block" {
      for_each = local.use_ip_allow_list ? [""] : []
      content {
      }
    }
    dynamic "allow" {
      for_each = local.use_ip_allow_list ? [] : [""]
      content {
      }
    }
  }

  dynamic "rule" {
    for_each = local.waf_front_end.rules

    content {
      name     = rule.value.name
      priority = rule.value.priority

      override_action {
        none {}
      }

      statement {
        managed_rule_group_statement {
          name        = rule.value.name
          vendor_name = "AWS"

          dynamic "rule_action_override" {
            for_each = lookup(rule.value, "count_overrides", [])
            content {
              name = rule_action_override.value
              action_to_use {
                count {}
              }
            }
          }
        }
      }

      visibility_config {
        metric_name                = rule.value.name
        cloudwatch_metrics_enabled = true
        sampled_requests_enabled   = true
      }
    }
  }

  visibility_config {
    metric_name                = "${local.prefix}-front-end"
    cloudwatch_metrics_enabled = true
    sampled_requests_enabled   = true
  }

  rule {
    name     = "body-size-limit-16kb"
    priority = 6

    action {
      block {}
    }

    statement {
      size_constraint_statement {
        comparison_operator = "GT"
        size                = 16384

        field_to_match {
          body {
            oversize_handling = "MATCH"
          }
        }

        text_transformation {
          priority = 0
          type     = "NONE"
        }
      }
    }

    visibility_config {
      cloudwatch_metrics_enabled = true
      metric_name                = "BodySizeLimit16KB"
      sampled_requests_enabled   = true
    }
  }

  rule {
    name     = "ip-allow-list"
    priority = 100

    action {
      allow {}
    }

    statement {
      ip_set_reference_statement {
        arn = aws_wafv2_ip_set.ip_allow_list.arn
      }
    }

    visibility_config {
      cloudwatch_metrics_enabled = true
      metric_name                = "AllowListIP"
      sampled_requests_enabled   = true
    }
  }
}

locals {
  waf_front_end = {
    rules = [
      {
        priority        = 1
        name            = "AWSManagedRulesCommonRuleSet"
        count_overrides = ["SizeRestrictions_BODY"]
      },
      {
        priority = 2
        name     = "AWSManagedRulesKnownBadInputsRuleSet"
      },
      {
        priority = 3
        name     = "AWSManagedRulesAmazonIpReputationList"
      },
      {
        priority = 4
        name     = "AWSManagedRulesLinuxRuleSet"
      },
      {
        priority = 5
        name     = "AWSManagedRulesUnixRuleSet"
      }
    ]
  }
}

resource "aws_wafv2_web_acl_logging_configuration" "front_end" {
  log_destination_configs = [data.aws_s3_bucket.halo_waf_logs_us_east_1.arn]
  provider                = aws.us_east_1
  resource_arn            = aws_wafv2_web_acl.front_end.arn
}
