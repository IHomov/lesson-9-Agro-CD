
# terraform {
#   backend "s3" {
#     bucket         = "ihomov-tf-state-lesson-8-9-578417824941"
#     key            = "lesson-8-9/terraform.tfstate"
#     region         = "us-west-2"
#     dynamodb_table = "terraform-state-lock-lesson-8-9"
#     encrypt        = true
#   }
# }