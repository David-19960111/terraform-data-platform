variable "shard_count" {
  type = number 
  default = 2
}

variable "data_lake_bucket_arn" {
    type = string
}

variable "tags" {
    type = map(string)
    default ={}
}

variable "environment" {
    type = string
}

variable "project" {
    type = string
}