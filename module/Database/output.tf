output "db-endpoint" {
  description = "The endpoint of the database"
  value = aws_db_instance.MainDatabase.endpoint
}

output "db-secret-arn" {
  description = "The rotated password of the master database"
  value = aws_db_instance.MainDatabase.master_user_secret[0].secret_arn
}