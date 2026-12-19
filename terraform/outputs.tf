output "kubeconfig_command" { value = "aws eks update-kubeconfig --name ${aws_eks_cluster.main.name} --region ${var.region}" }
