#!/bin/bash
# Reference user data for Amazon Linux 2023.
# Installs nginx and copies the website from S3 when the instance first starts.
# The instance needs an IAM role that can read the bucket.
set -euxo pipefail

BUCKET="YOUR-BUCKET-NAME"

dnf install -y nginx
aws s3 sync "s3://${BUCKET}/" /usr/share/nginx/html/ --delete
systemctl enable --now nginx
