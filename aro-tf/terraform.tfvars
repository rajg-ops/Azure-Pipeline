resource_group_name = "aro-rg"
cluster_name        = "my-aro-cluster"
domain              = "myaro.example.com"

# Obtain from Red Hat portal: cloud.redhat.com
pull_secret = <<EOF
{
  "auths": {
     ...
  }
}
EOF
