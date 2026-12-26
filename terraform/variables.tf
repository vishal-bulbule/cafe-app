variable "project_id" {
  type    = string
  default = "tt-kc-dev" # your project ID
}

variable "region" {
  type    = string
  default = "us-central1"
}

# Gets the alert, and may call the two private services.
variable "oncall_email" {
  type = string
}
