output "netflix-instance-public-ip" {
  value = aws_instance.netflix.public_ip
}

output "netflix-instance-epi" {
  value = aws_eip.netflix_eip.public_ip
}