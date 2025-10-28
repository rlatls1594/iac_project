# 환경 이름(stage/prod)
variable "environment" {
  description = "환경 이름"
  type        = string
  default     = "stage" # stage 환경 기준
}