variable "env_name" { type = string }
variable "db_name" { default = "leads_db" }
variable "db_user" { type = string }
variable "db_password" {
    type = string
    sensitive = true
}
variable "vpc_id" { type = string }
variable "private_subnets" { type = list(string) }
variable "lambda_sg_id" { type = string }
