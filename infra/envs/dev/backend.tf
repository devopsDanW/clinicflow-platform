terraform {
  backend "s3" {
    bucket       = "clinicflow-tfstate-286869470478"
    key          = "dev/terraform.tfstate"
    region       = "ap-southeast-2"
    use_lockfile = true
  }
}