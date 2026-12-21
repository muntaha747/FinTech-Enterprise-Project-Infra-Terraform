terraform {
  backend "s3" {
    bucket       = "fintech-remote-backed-statefiles"
    key          = "workstation/env/prod/workstation.tfstate"
    region       = "us-east-1"
    use_lockfile = true
    encrypt      = true
  }
}
