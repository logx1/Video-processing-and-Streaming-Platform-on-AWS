# 1. Create the Input Bucket
resource "aws_s3_bucket" "video_input_bucket" {
  bucket = "lab-video-input-abdelmajid"
}

# 2. Create the Output Bucket
resource "aws_s3_bucket" "video_output_bucket" {
  bucket = "lab-video-output-abdelmajid"
}