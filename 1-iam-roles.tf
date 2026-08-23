# 1. Define the IAM Role with EC2 as the trusted entity
resource "aws_iam_role" "iam_role_video_lab" {
  name = "iam_role_video_lab"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "ec2.amazonaws.com"
        }
      }
    ]
  })
}


resource "aws_iam_role_policy_attachment" "s3_full_access" {
  role       = aws_iam_role.iam_role_video_lab.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonS3FullAccess"
}


resource "aws_iam_role_policy_attachment" "sqs_full_access" {
  role       = aws_iam_role.iam_role_video_lab.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSQSFullAccess"
}


resource "aws_iam_role_policy_attachment" "dynamodb_full_access" {
  role       = aws_iam_role.iam_role_video_lab.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonDynamoDBFullAccess"
}