# IAM role for the AWS Load Balancer Controller, linked to its Kubernetes service account
module "aws_lb_controller_pod_identity" {
  source  = "terraform-aws-modules/eks-pod-identity/aws"
  version = "~> 2.0"
  name                            = "aws-lb-controller-${var.environment}"
  attach_aws_lb_controller_policy = true
  associations = {
    this = {
      cluster_name    = aws_eks_cluster.eks_control_plane.name
      namespace       = "platform-tools"
      service_account = "aws-load-balancer-controller"
    }
  }
  depends_on = [aws_eks_addon.pod_identity_agent]
}