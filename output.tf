output "load-balancer-arn" {
  value = module.ApplicationLB.load-balancer-arn
}

output "load-balancer-dns" {
  value = module.ApplicationLB.load-balancer-dns
}