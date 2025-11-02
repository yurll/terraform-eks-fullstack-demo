# resource "kubernetes_service_account" "karpenter_sa" {
#   metadata {
#     name      = "karpenter"
#     namespace = "kube-system"
#     annotations = {
#       "eks.amazonaws.com/role-arn" = module.karpenter.node_iam_role_arn
#     }
#     labels = {
#       "app.kubernetes.io/name" = "karpenter"
#     }
#   }
#   depends_on = [module.eks]
# }
