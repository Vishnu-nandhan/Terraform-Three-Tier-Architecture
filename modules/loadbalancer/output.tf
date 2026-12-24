# output "target_group_arn" {
#   description = "The arn of the target group"
#   value = aws_lb_target_group.LB_TargetGroup[*].id
# }

output "load-balancer-arn" {
  description = "the arn of the created loadbalancer"
  value = aws_lb.LoadBalancer.arn
}

output "load-balancer-dns" {
  description = "the dns_name of the created loadbalancer for testing purpose"
  value = aws_lb.LoadBalancer.dns_name
}

output "load-balancer-zone_id" {
  description = "The zone of the created Load Balancer"
  value = aws_lb.LoadBalancer.zone_id
}