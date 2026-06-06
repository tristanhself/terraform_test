# What did I do?

1. Added providers.tf file for the provider information.
2. Variablised the AWS Region, to allow deployment else where easily.
3. Corrected the tag name on nginx_alb, was using var.env instead of var.environment.
4. Split all the infrastructure (network) components into a new tf file called vpc.tf for ease of management.
5. Public Subnets (public-1 and public-2) both had the same subnet specified twice. Must be unique in a VPC.
6. Double up the NAT gateways across two AZ for resilience, means another EIP too, which has a cost implication.
7. Swapped the config for the Nat GW to use the domain, and included a depends_on so that the depdency grpah is given a clue.
8. Swapped web-2 subnet to follow a sequence of subnets, rather than just skip from 10.0.2.0/24 to 10.0.6.0/24 instead.
9. Variablise all of the CIDR block, and automate creating multiple AZ items...i.e. the subnet increasing by X each time.
10. Add comments for clarity of sections.
11. Some naming mistakes on the subnets and them refering to other subnets and route table associations. Corrected these.
12. Database bound to public subnet not db subnet, best practice is it not in a public subnet. Swapped to Database subnet instead.
13. Replaced "name" with "db_name" on the rds instance definition; old naming schama.
14. Add a .gitignore file so when committed, we're not commiting the state etc. to git too.
15. ecs_execution_role was missing from nginx-task
16. Incorrect port configuration on load_balancer definition within the nginx-service, should be port 80 not 81. Corrected this.
17. The nginx target group needed target_type = "ip" adding. Because ECS is using Awsvpc, each gets its own IP, so need to target the task's IP, not the instance.
18. The "aws_lb_target_group_attachment" isn't needed if the target type is IP, so it registers itself via the load-balancer within the nginx-service (AWS ECS Service) Definition.
19. Database definition: engine_version         = "13" instead of "postgres13" in the DB definition. instance_class = "db.t2.micro" needs to be: "db.t3.micro"
20. Missing inbound traffic on the ecs-sgrp Security group to allow the ALB to talk to the service.
21. Missing the number of desired counts in the definition of the ECS Service, set this to 1, otherwise defaulted to 0 instance, so no containers (tasks) were running.
22. Tweak the database-sgrp Security Group, rather than allowing 0.0.0.0/0 (i.e. anything), its better to specify a RFC1918 range or the Security Group of the source, e.g. ECS in this example.

![Example Operation](./terraform_test.jpg)
![Terraform Output](./terraform_test2.jpg)


# Future Improvements

Some possible future improvements.

1. Input validiation
2. interpolating names of environment into each object name for easier identification.
3. Move from having local state, and instead store the state in AWS S3 (with locking via a DynamoDB table) or perhaps git instead.
4. Could put the routes outside of the route table definition, e.g. can be easy to manage. And can avoid weird dependency issues.

resource "aws_route" "route-public-a-default" {
  route_table_id         = aws_route_table.rt-public-a.id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = aws_internet_gateway.igw.id
}

5. Use secrets manager to interpolate the secrets in e.g. username/password for database so you don't have it in the code, or use a environment wrapper and then load the environment variables in, so the code committed to version control is not including credentials.
