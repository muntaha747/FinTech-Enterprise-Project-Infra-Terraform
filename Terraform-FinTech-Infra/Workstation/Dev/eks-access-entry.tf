resource "aws_eks_access_entry" "ops_workstation" {
  cluster_name  = "FinTech-Cluster-Dev"
  principal_arn = aws_iam_role.workstation.arn
  type          = "STANDARD"
}

resource "aws_eks_access_policy_association" "ops_workstation_admin" {
  cluster_name  = "FinTech-Cluster-Dev"
  principal_arn = aws_iam_role.workstation.arn
  policy_arn    = "arn:aws:eks::aws:cluster-access-policy/AmazonEKSClusterAdminPolicy"
  access_scope {
    type = "cluster"
  }
  depends_on = [aws_eks_access_entry.ops_workstation]
}