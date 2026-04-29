resource "google_sql_database_instance" "airbyte_test" {
  name             = var.instance_name
  project          = var.project_id
  region           = var.region
  database_version = "POSTGRES_15"
  deletion_protection = false

  settings {
    tier            = "db-f1-micro"
    disk_type       = "PD_HDD"
    disk_size       = 10
    disk_autoresize = false

    backup_configuration {
      enabled = false
    }

    ip_configuration {
      ipv4_enabled = true
    }
  }
}

resource "google_sql_database" "source" {
  name     = "source"
  instance = google_sql_database_instance.airbyte_test.name
  project  = var.project_id
}

resource "google_sql_database" "destination" {
  name     = "destination"
  instance = google_sql_database_instance.airbyte_test.name
  project  = var.project_id
}

resource "google_sql_user" "app_src" {
  name     = "app_src"
  instance = google_sql_database_instance.airbyte_test.name
  password = var.app_src_password
  project  = var.project_id
}

resource "google_sql_user" "app_dst" {
  name     = "app_dst"
  instance = google_sql_database_instance.airbyte_test.name
  password = var.app_dst_password
  project  = var.project_id
}
