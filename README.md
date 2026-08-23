# Video Lab - Automated Video Processing Pipeline on AWS

This project demonstrates an automated video processing pipeline built entirely on AWS. It allows users to upload videos through a web interface, automatically processes the videos using EC2 workers, and then serves the processed videos for streaming.

## Architecture

The architecture consists of a Flask web server, an EC2 worker server for processing videos, Amazon S3 for storage, Amazon SQS for decoupling, and Amazon DynamoDB for tracking video state and metadata.

```text
+-------------------+
|                   |
|       User        |
|                   |
+---------+---------+
          |
          |
          v
+-------------------+                                  +-------------------+
|                   |                                  |                   |
|    Web Server     +----------- Upload -------------->+    Input Bucket   |
|     (Flask)       |                                  |       (S3)        |
|                   +<--------- Stream Video ----------+                   |
+--+-------------+--+                                  +---------+---------+
   |             ^                                               |
   |             |                                               |
 Read            |                                             Event
   |             |                                               |
   |             |                                               v
   |   +---------+---------+                           +---------+---------+
   |   |                   |                           |                   |
   |   |   Worker Server   +<------- Download ---------+     SQS Queue     |
   |   |     (FFmpeg)      |                           |                   |
   |   |                   |                           +-------------------+
   |   +--+-------------+--+
   |      |             |
   |    Update        Upload
   |      |             |
   v      v             v
+--+------+---------+ +-+-----------------+            +-------------------+
|                   | |                   |            |                   |
|     DynamoDB      | |   Output Bucket   |            |        IAM        |
|  (VideoCatalog)   | |       (S3)        |            |                   |
+-------------------+ +-------------------+            +-------------------+
```

## Infrastructure as Code

The infrastructure is provisioned using Terraform.

### Prerequisites

* [Terraform](https://developer.hashicorp.com/terraform/downloads) (version >= 1.0)
* [AWS CLI](https://docs.aws.amazon.com/cli/latest/userguide/cli-chap-getting-started.html) configured with appropriate credentials
* An AWS account

### Deployment Instructions

1. **Initialize Terraform**
    Navigate to the project directory and run:

    ```bash
    terraform init
    ```

2. **Review the Deployment Plan**
    See the resources that Terraform will create:

    ```bash
    terraform plan
    ```

3. **Apply the Configuration**
    Deploy the resources to AWS:

    ```bash
    terraform apply
    ```

    Confirm with `yes` when prompted.

4. **Access the Application**
    After a successful deployment, Terraform will output the public IP of the Web Server. You can access the application by navigating to this IP in your web browser.

## Components

* **Web Server:** An EC2 instance running a Flask application that provides the UI for uploading and viewing videos.
* **Worker Server:** An EC2 instance that constantly polls the SQS queue for new videos, downloads them, processes them using FFmpeg, and uploads the results to the Output Bucket.
* **Input Bucket (S3):** Stores the raw video files uploaded by the user.
* **Output Bucket (S3):** Stores the processed video files ready for streaming.
* **SQS Queue:** Receives event notifications from the Input Bucket and holds messages for the Worker Server.
* **DynamoDB:** Stores metadata about the videos, including their current processing status (e.g., Queued, Processing, Ready).
* **IAM:** Provides the necessary roles and permissions for the EC2 instances to interact with S3, SQS, and DynamoDB.

  <img width="622" height="753" alt="image" src="https://github.com/user-attachments/assets/40ed4739-4789-4890-9399-906dda635bea" />

