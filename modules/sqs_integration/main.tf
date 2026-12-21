resource "aws_lambda_event_source_mapping" "receive_amount_of_developers" {
  # Use the alias ARN (not the unqualified name) so SQS invokes the published version behind the alias.
  # Invoking $LATEST would bypass SnapStart and provisioned concurrency.
  function_name           = var.lambda.lambda_arn
  event_source_arn        = var.queue_arn
  function_response_types = ["ReportBatchItemFailures"]
  batch_size              = var.batch_size

  dynamic "scaling_config" {
    for_each = var.maximum_concurrency != null ? [true] : []
    content {
      maximum_concurrency = var.maximum_concurrency
    }
  }
}

data "aws_iam_policy_document" "this" {
  statement {
    effect = "Allow"

    resources = [
      var.queue_arn
    ]

    actions = [
      "sqs:ReceiveMessage",
      "sqs:DeleteMessage",
      "sqs:GetQueueAttributes"
    ]
  }
}

resource "aws_iam_role_policy" "this" {
  role   = var.lambda.role_name
  policy = data.aws_iam_policy_document.this.json
}
