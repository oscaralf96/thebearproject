variable "env_name" { type = string }
variable "private_subnets" { type = list(string) }
variable "lambda_sg_id" { type = string }
variable "db_endpoint" { type = string }
variable "db_user" { type = string }
variable "db_password" {
    type = string
    sensitive = true
}
variable "image_tag" { default = "latest" }
