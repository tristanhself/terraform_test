output "lb_dns_name" {
  description = "The DNS name of the load balancer"
  value       = aws_lb.nginx_alb.dns_name
}

output "output-eip-nat_a" {
    description = "EIP for NAT Gateway A"
    value = aws_eip.nat_a.public_ip
}

output "output-eip-nat_b" {
    description = "EIP for NAT Gateway B"
    value = aws_eip.nat_b.public_ip
}