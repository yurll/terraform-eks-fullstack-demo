# Use the official EKS module
module "eks" {
  source  = "terraform-aws-modules/eks/aws"
  version = ">= 21.4.0"

  name               = "fullstack-demo-cluster-${var.env_tags.Environment}"
  kubernetes_version = "1.34"

  endpoint_public_access                   = false
  enable_cluster_creator_admin_permissions = true

  vpc_id     = module.vpc.vpc_id
  subnet_ids = module.vpc.private_subnets

  addons = {
    coredns = {}
    eks-pod-identity-agent = {
      before_compute = true
    }
    kube-proxy = {}
    vpc-cni = {
      before_compute = true
    }
  }
  security_group_additional_rules = {
    allow_from_bastion = {
      description              = "Allow access from bastion host"
      from_port                = 443
      to_port                  = 443
      protocol                 = "tcp"
      source_security_group_id = data.terraform_remote_state.mgmt.outputs.bastion_security_group_id
      type                     = "ingress"
    }
  }
  eks_managed_node_groups = {
    karpenter = {
      ami_type       = "BOTTLEROCKET_x86_64"
      instance_types = ["t3.medium"]

      min_size     = 1
      max_size     = 1
      desired_size = 1

      labels = {
        # Used to ensure Karpenter runs on nodes that it does not manage
        "karpenter.sh/controller" = "true"
      }
      key_name = "temp-eks-node" # TODO: remove before production
    }
  }

  node_security_group_tags = merge(var.base_tags, var.env_tags, {
    # NOTE - if creating multiple security groups with this module, only tag the
    # security group that Karpenter should utilize with the following tag
    # (i.e. - at most, only one security group should have this tag in your account)
    "karpenter.sh/discovery" = "fullstack-demo-cluster-${var.env_tags.Environment}"
  })

  # Basic tags
  tags = merge(var.base_tags, var.env_tags)
}

module "karpenter" {
  source = "terraform-aws-modules/eks/aws//modules/karpenter"

  cluster_name = module.eks.cluster_name

  # Attach additional IAM policies to the Karpenter node IAM role
  node_iam_role_additional_policies = {
    AmazonSSMManagedInstanceCore = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
  }

  node_iam_role_use_name_prefix   = false
  node_iam_role_name              = "fullstack-demo-cluster-${var.env_tags.Environment}"
  create_pod_identity_association = true
}

module "karpenter_disabled" {
  source = "terraform-aws-modules/eks/aws//modules/karpenter"

  create = false
}

resource "helm_release" "karpenter" {
  namespace  = "kube-system"
  name       = "karpenter"
  repository = "oci://public.ecr.aws/karpenter"
  chart      = "karpenter"
  version    = "1.6.0"
  wait       = false

  values = [
    <<-EOT
    nodeSelector:
      karpenter.sh/controller: 'true'
    dnsPolicy: Default
    settings:
      clusterName: ${module.eks.cluster_name}
      clusterEndpoint: ${module.eks.cluster_endpoint}
      interruptionQueue: ${module.karpenter.queue_name}
    webhook:
      enabled: false
    EOT
  ]
}
