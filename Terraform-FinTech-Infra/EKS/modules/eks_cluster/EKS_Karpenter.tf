module "karpenter" {
  source       = "terraform-aws-modules/eks/aws//modules/karpenter"
  version      = "~> 21.0"
  cluster_name = aws_eks_cluster.eks_control_plane.name

  # Must match where Argo CD installs the chart (folder name = namespace)
  namespace                       = "platform-tools"
  enable_inline_policy            = true
  create_pod_identity_association = true

  # Role for the nodes Karpenter launches, plus SSM so you can log in
  node_iam_role_additional_policies = {
    AmazonSSMManagedInstanceCore = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
  }
  tags       = var.tags
  depends_on = [aws_eks_addon.pod_identity_agent]
}

################################### Discovery Tags ################################
resource "aws_ec2_tag" "karpenter_subnets" {
  for_each    = toset(var.private_subnet_ids)
  resource_id = each.value
  key         = "karpenter.sh/discovery"
  value       = aws_eks_cluster.eks_control_plane.name
}

resource "aws_ec2_tag" "karpenter_node_sg" {
  resource_id = aws_eks_cluster.eks_control_plane.vpc_config[0].cluster_security_group_id
  key         = "karpenter.sh/discovery"
  value       = aws_eks_cluster.eks_control_plane.name
}