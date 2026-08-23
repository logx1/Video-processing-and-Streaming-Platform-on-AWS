# Link S3 to SQS (Event Notification)
resource "aws_s3_bucket_notification" "video_upload_event" {
  # References the input bucket created in Step 1
  bucket = aws_s3_bucket.video_input_bucket.id 

  queue {
    id            = "VideoUploadEvent"
    queue_arn     = aws_sqs_queue.video_queue.arn
    events        = ["s3:ObjectCreated:*"] # This covers "All object create events"
  }

  # IMPORTANT: Terraform must apply the SQS access policy BEFORE creating this notification.
  # Otherwise, AWS will reject the notification because S3 won't have permission yet.
  depends_on = [aws_sqs_queue_policy.video_queue_policy]
}