variable "db_password" {
    type = string
    sensitive = true
}

variable "bucket_name" {
    type = string
}

variable "env_name" {
  type = string
}

variable "aws_region" {
  type = string
}

variable "aws_profile" {
  type = string
}

variable "db_user" {
    type = string
}

variable "account_id" {
  type = string
}