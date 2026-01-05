resource "aws_s3_bucket" "tf_s3_bucket" {
  bucket = "tf-test-bucket-12345678901"

  tags = {
    Name = "Terraform-Test-Bucket"
  }
}

resource "aws_s3_object" "tf_s3_object" {
  for_each = fileset("${path.module}/images", "**")

  bucket = aws_s3_bucket.tf_s3_bucket.id
  key    = "images/${each.value}"
  source = "${path.module}/images/${each.value}"
}
