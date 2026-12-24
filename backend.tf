terraform {
  backend "s3" {
    bucket = "statefilebackups3"
    region = "ap-south-1"
    use_lockfile = true
    encrypt = true
  }
}