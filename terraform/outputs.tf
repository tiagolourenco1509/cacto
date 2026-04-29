output "instance_connection_name" {
  description = "Connection name para Cloud SQL Auth Proxy"
  value       = google_sql_database_instance.airbyte_test.connection_name
}

output "instance_public_ip" {
  description = "IP público da instância"
  value       = google_sql_database_instance.airbyte_test.public_ip_address
}
