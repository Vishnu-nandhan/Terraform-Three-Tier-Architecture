resource "aws_lb" "LoadBalancer" {
  load_balancer_type = var.lb-details.load_balancer_type
  name = var.lb-details.name
  internal = var.lb-details.internal
  ip_address_type = var.lb-details.ip_address_type

  security_groups = var.lb-details.security_groups
  subnets = var.lb-details.subnets
}

resource "aws_lb_listener" "name" {
  for_each          = var.alb-listener
  port              = each.value.port
  protocol          = each.value.protocol
  load_balancer_arn = aws_lb.LoadBalancer.arn
  ssl_policy        = each.value.ssl_policy
  certificate_arn   = each.value.certificate_arn

  default_action {
    type             = each.value.default_action.type
    target_group_arn = each.value.default_action.type == "forward" ? aws_lb_target_group.LB_TargetGroup.arn : null

    dynamic "redirect" {
      for_each = each.value.default_action.redirect == null ? [] : [each.value.default_action.redirect]
      content {
        port        = redirect.value.port
        protocol    = redirect.value.protocol
        status_code = redirect.value.status_code
      }
    }
  }
}

resource "aws_lb_target_group" "LB_TargetGroup" {
    target_type = var.target-group.target_type
    name = var.target-group.name
    protocol = var.target-group.protocol
    port = var.target-group.port
    ip_address_type = var.target-group.ip_address_type
    vpc_id = var.vpc_id

    health_check {
      protocol = var.target-group.health_check.protocol
      port = var.target-group.health_check.port
      path = var.target-group.health_check.path
    }
}

resource "aws_lb_target_group_attachment" "LB_Attachment" {
    # target_group_arn = aws_lb_target_group.LB_TargetGroup[each.value.target_group_key].arn
    # target_id = each.value.target_id ### Instances 
    # port = each.value.port

    for_each = {
      for index, id in var.tg-attachment.target_id : tostring(index) => id
    }

    target_group_arn = aws_lb_target_group.LB_TargetGroup.arn
    target_id = each.value
    port = var.tg-attachment.port
}