resource "aws_iam_policy" "alb_controller" {
  name_prefix = "AWSLoadBalancerControllerIAMPolicy"
  description = "Policy for AWS Load Balancer Controller to manage ALBs/NLBs"
  policy      = file("${path.module}/../../iam_policy.json")
}

output "aws_alb_controller_policy_arn" {
  value = aws_iam_policy.alb_controller.arn
}
