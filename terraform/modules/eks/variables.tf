variable "name" { type=string }
variable "subnet_ids" { type=list(string) }
variable "kubernetes_version" { type=string default="1.31" }
variable "instance_types" { type=list(string) default=["t3.medium"] }
variable "min_size" { type=number default=2 }
variable "desired_size" { type=number default=2 }
variable "max_size" { type=number default=4 }
variable "tags" { type=map(string) default={} }
