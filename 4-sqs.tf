# 1. Create the SQS Queue (Standard is the default type)
resource "aws_sqs_queue" "video_queue" {
  name = "VideoQueue"
}

# 2. Configure Access Policy to allow the S3 input bucket to send messages
resource "aws_sqs_queue_policy" "video_queue_policy" {
  queue_url = aws_sqs_queue.video_queue.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Service = "s3.amazonaws.com"
        }
        Action   = "sqs:SendMessage"
        # Terraform automatically grabs the exact Queue ARN here:
        Resource = aws_sqs_queue.video_queue.arn
        Condition = {
          ArnLike = {
            # Using your unique bucket name from the previous step:
            "aws:SourceArn" = "arn:aws:s3:::lab-video-input-abdelmajid"
          }
        }
      }
    ]
  })
}

# 3. Output the Queue URL so you can easily copy it for your Python code
output "video_queue_url" {
  description = "The URL of the SQS VideoQueue"
  value       = aws_sqs_queue.video_queue.id
}