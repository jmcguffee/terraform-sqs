# Mock AWS provider for testing
mock_provider "aws" {}

# Test 1: Basic Standard Queue
run "basic_standard_queue" {
  command = plan

  variables {
    name = "test-queue"
  }

  assert {
    condition     = aws_sqs_queue.this.name == "test-queue"
    error_message = "Queue name should be 'test-queue'"
  }

  assert {
    condition     = aws_sqs_queue.this.fifo_queue == false
    error_message = "Queue should not be a FIFO queue by default"
  }

  assert {
    condition     = aws_sqs_queue.this.visibility_timeout_seconds == 30
    error_message = "Default visibility timeout should be 30 seconds"
  }

  assert {
    condition     = aws_sqs_queue.this.message_retention_seconds == 345600
    error_message = "Default message retention should be 4 days (345600 seconds)"
  }

  assert {
    condition     = aws_sqs_queue.this.max_message_size == 262144
    error_message = "Default max message size should be 256 KB (262144 bytes)"
  }

  assert {
    condition     = aws_sqs_queue.this.delay_seconds == 0
    error_message = "Default delay should be 0 seconds"
  }

  assert {
    condition     = aws_sqs_queue.this.receive_wait_time_seconds == 0
    error_message = "Default receive wait time should be 0 seconds"
  }

  assert {
    condition     = aws_sqs_queue.this.sqs_managed_sse_enabled == true
    error_message = "SQS managed SSE should be enabled by default"
  }

  assert {
    condition     = length(aws_sqs_queue.dlq) == 0
    error_message = "DLQ should not be created by default"
  }
}

# Test 2: FIFO Queue
run "fifo_queue" {
  command = plan

  variables {
    name                        = "test-queue.fifo"
    fifo_queue                  = true
    content_based_deduplication = true
    deduplication_scope         = "messageGroup"
    fifo_throughput_limit       = "perMessageGroupId"
  }

  assert {
    condition     = aws_sqs_queue.this.name == "test-queue.fifo"
    error_message = "FIFO queue name should end with .fifo"
  }

  assert {
    condition     = aws_sqs_queue.this.fifo_queue == true
    error_message = "Queue should be a FIFO queue"
  }

  assert {
    condition     = aws_sqs_queue.this.content_based_deduplication == true
    error_message = "Content-based deduplication should be enabled"
  }

  assert {
    condition     = aws_sqs_queue.this.deduplication_scope == "messageGroup"
    error_message = "Deduplication scope should be 'messageGroup'"
  }

  assert {
    condition     = aws_sqs_queue.this.fifo_throughput_limit == "perMessageGroupId"
    error_message = "FIFO throughput limit should be 'perMessageGroupId'"
  }
}

# Test 3: Queue with Custom Settings
run "queue_with_custom_settings" {
  command = plan

  variables {
    name                       = "custom-queue"
    visibility_timeout_seconds = 60
    message_retention_seconds  = 86400
    max_message_size           = 131072
    delay_seconds              = 5
    receive_wait_time_seconds  = 10
  }

  assert {
    condition     = aws_sqs_queue.this.visibility_timeout_seconds == 60
    error_message = "Visibility timeout should be 60 seconds"
  }

  assert {
    condition     = aws_sqs_queue.this.message_retention_seconds == 86400
    error_message = "Message retention should be 1 day (86400 seconds)"
  }

  assert {
    condition     = aws_sqs_queue.this.max_message_size == 131072
    error_message = "Max message size should be 128 KB (131072 bytes)"
  }

  assert {
    condition     = aws_sqs_queue.this.delay_seconds == 5
    error_message = "Delay should be 5 seconds"
  }

  assert {
    condition     = aws_sqs_queue.this.receive_wait_time_seconds == 10
    error_message = "Receive wait time should be 10 seconds (long polling)"
  }
}

# Test 4: Queue with Dead Letter Queue
run "queue_with_dlq" {
  command = plan

  variables {
    name              = "queue-with-dlq"
    create_dlq        = true
    max_receive_count = 5
  }

  assert {
    condition     = length(aws_sqs_queue.dlq) == 1
    error_message = "DLQ should be created when create_dlq is true"
  }

  assert {
    condition     = aws_sqs_queue.dlq[0].name == "queue-with-dlq-dlq"
    error_message = "DLQ name should be derived from main queue name"
  }

  assert {
    condition     = aws_sqs_queue.dlq[0].message_retention_seconds == 1209600
    error_message = "DLQ message retention should default to 14 days (1209600 seconds)"
  }

  assert {
    condition     = aws_sqs_queue.this.redrive_policy != null
    error_message = "Redrive policy should be set when DLQ is created"
  }
}

# Test 5: FIFO Queue with DLQ
run "fifo_queue_with_dlq" {
  command = plan

  variables {
    name       = "fifo-queue.fifo"
    fifo_queue = true
    create_dlq = true
  }

  assert {
    condition     = aws_sqs_queue.dlq[0].name == "fifo-queue-dlq.fifo"
    error_message = "FIFO DLQ name should end with .fifo suffix"
  }

  assert {
    condition     = aws_sqs_queue.dlq[0].fifo_queue == true
    error_message = "DLQ should also be a FIFO queue"
  }
}

# Test 6: Queue with Custom DLQ Name
run "queue_with_custom_dlq_name" {
  command = plan

  variables {
    name       = "main-queue"
    create_dlq = true
    dlq_name   = "custom-dlq-name"
  }

  assert {
    condition     = aws_sqs_queue.dlq[0].name == "custom-dlq-name"
    error_message = "DLQ should use custom name when provided"
  }
}

# Test 7: Queue with KMS Encryption
run "queue_with_kms_encryption" {
  command = plan

  variables {
    name                              = "encrypted-queue"
    kms_master_key_id                 = "alias/my-key"
    kms_data_key_reuse_period_seconds = 600
  }

  assert {
    condition     = aws_sqs_queue.this.kms_master_key_id == "alias/my-key"
    error_message = "KMS master key ID should be set"
  }

  assert {
    condition     = aws_sqs_queue.this.kms_data_key_reuse_period_seconds == 600
    error_message = "KMS data key reuse period should be 600 seconds"
  }

  assert {
    condition     = aws_sqs_queue.this.sqs_managed_sse_enabled == null
    error_message = "SQS managed SSE should be null when KMS is used"
  }
}

# Test 8: Queue with DLQ and Different Encryption
run "queue_with_dlq_different_encryption" {
  command = plan

  variables {
    name                  = "queue-diff-encryption"
    create_dlq            = true
    kms_master_key_id     = "alias/main-key"
    dlq_kms_master_key_id = "alias/dlq-key"
  }

  assert {
    condition     = aws_sqs_queue.this.kms_master_key_id == "alias/main-key"
    error_message = "Main queue should use main-key"
  }

  assert {
    condition     = aws_sqs_queue.dlq[0].kms_master_key_id == "alias/dlq-key"
    error_message = "DLQ should use dlq-key"
  }
}

# Test 9: Queue with Tags
run "queue_with_tags" {
  command = plan

  variables {
    name = "tagged-queue"
    tags = {
      Environment = "production"
      Team        = "platform"
    }
  }

  assert {
    condition     = aws_sqs_queue.this.tags["Environment"] == "production"
    error_message = "Queue should have Environment tag"
  }

  assert {
    condition     = aws_sqs_queue.this.tags["Team"] == "platform"
    error_message = "Queue should have Team tag"
  }

  assert {
    condition     = aws_sqs_queue.this.tags["Name"] == "tagged-queue"
    error_message = "Queue should have Name tag set to queue name"
  }
}

# Test 10: Queue with DLQ and Additional DLQ Tags
run "queue_with_dlq_tags" {
  command = plan

  variables {
    name       = "dlq-tagged-queue"
    create_dlq = true
    tags = {
      Environment = "staging"
    }
    dlq_tags = {
      Purpose = "dead-letter"
    }
  }

  assert {
    condition     = aws_sqs_queue.dlq[0].tags["Environment"] == "staging"
    error_message = "DLQ should inherit main queue tags"
  }

  assert {
    condition     = aws_sqs_queue.dlq[0].tags["Purpose"] == "dead-letter"
    error_message = "DLQ should have additional DLQ-specific tags"
  }
}

# Test 11: Queue without SSE
run "queue_without_sse" {
  command = plan

  variables {
    name                    = "unencrypted-queue"
    sqs_managed_sse_enabled = false
  }

  assert {
    condition     = aws_sqs_queue.this.sqs_managed_sse_enabled == false
    error_message = "SQS managed SSE should be disabled"
  }

  assert {
    condition     = aws_sqs_queue.this.kms_master_key_id == null
    error_message = "KMS should not be set"
  }
}

# Test 12: Queue with Custom DLQ Retention
run "queue_with_custom_dlq_retention" {
  command = plan

  variables {
    name                          = "dlq-retention-queue"
    create_dlq                    = true
    message_retention_seconds     = 86400
    dlq_message_retention_seconds = 604800
  }

  assert {
    condition     = aws_sqs_queue.this.message_retention_seconds == 86400
    error_message = "Main queue retention should be 1 day"
  }

  assert {
    condition     = aws_sqs_queue.dlq[0].message_retention_seconds == 604800
    error_message = "DLQ retention should be 7 days (604800 seconds)"
  }
}

# Test 13: Outputs Validation
run "outputs_validation" {
  command = plan

  variables {
    name       = "output-test-queue"
    create_dlq = true
  }

  assert {
    condition     = output.queue_name == "output-test-queue"
    error_message = "Queue name output should match input"
  }

  assert {
    condition     = output.dlq_name == "output-test-queue-dlq"
    error_message = "DLQ name output should be derived correctly"
  }
}

# Test 14: Outputs without DLQ
run "outputs_without_dlq" {
  command = plan

  variables {
    name = "no-dlq-queue"
  }

  assert {
    condition     = output.queue_name == "no-dlq-queue"
    error_message = "Queue name output should be set"
  }

  assert {
    condition     = output.dlq_name == null
    error_message = "DLQ name output should be null when DLQ is not created"
  }

  assert {
    condition     = output.dlq_arn == null
    error_message = "DLQ ARN output should be null when DLQ is not created"
  }

  assert {
    condition     = output.dlq_url == null
    error_message = "DLQ URL output should be null when DLQ is not created"
  }
}

# Test 15: Full Configuration
run "full_configuration" {
  command = plan

  variables {
    name                              = "full-config.fifo"
    fifo_queue                        = true
    content_based_deduplication       = true
    deduplication_scope               = "queue"
    fifo_throughput_limit             = "perQueue"
    visibility_timeout_seconds        = 120
    message_retention_seconds         = 604800
    max_message_size                  = 65536
    delay_seconds                     = 10
    receive_wait_time_seconds         = 20
    kms_master_key_id                 = "alias/sqs-key"
    kms_data_key_reuse_period_seconds = 3600
    create_dlq                        = true
    dlq_name                          = "full-config-dlq.fifo"
    dlq_message_retention_seconds     = 1209600
    max_receive_count                 = 10
    dlq_kms_master_key_id             = "alias/sqs-dlq-key"
    tags = {
      Application = "test-app"
      Owner       = "team-a"
    }
    dlq_tags = {
      Type = "dead-letter"
    }
  }

  # FIFO assertions
  assert {
    condition     = aws_sqs_queue.this.fifo_queue == true
    error_message = "Queue should be FIFO"
  }

  assert {
    condition     = aws_sqs_queue.this.content_based_deduplication == true
    error_message = "Content-based deduplication should be enabled"
  }

  assert {
    condition     = aws_sqs_queue.this.deduplication_scope == "queue"
    error_message = "Deduplication scope should be queue-level"
  }

  # Queue settings assertions
  assert {
    condition     = aws_sqs_queue.this.visibility_timeout_seconds == 120
    error_message = "Visibility timeout should be 120 seconds"
  }

  assert {
    condition     = aws_sqs_queue.this.receive_wait_time_seconds == 20
    error_message = "Long polling should be set to 20 seconds"
  }

  # Encryption assertions
  assert {
    condition     = aws_sqs_queue.this.kms_master_key_id == "alias/sqs-key"
    error_message = "Main queue should use specified KMS key"
  }

  assert {
    condition     = aws_sqs_queue.dlq[0].kms_master_key_id == "alias/sqs-dlq-key"
    error_message = "DLQ should use specified DLQ KMS key"
  }

  # DLQ assertions
  assert {
    condition     = aws_sqs_queue.dlq[0].name == "full-config-dlq.fifo"
    error_message = "DLQ should use custom name"
  }

  assert {
    condition     = aws_sqs_queue.dlq[0].fifo_queue == true
    error_message = "DLQ should also be FIFO"
  }

  # Tag assertions
  assert {
    condition     = aws_sqs_queue.this.tags["Application"] == "test-app"
    error_message = "Main queue should have Application tag"
  }

  assert {
    condition     = aws_sqs_queue.dlq[0].tags["Type"] == "dead-letter"
    error_message = "DLQ should have additional Type tag"
  }
}
