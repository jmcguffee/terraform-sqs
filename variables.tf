variable "name" {
  description = "Name of the SQS queue. For FIFO queues, the name must end with the .fifo suffix."
  type        = string
}

variable "fifo_queue" {
  description = "Boolean designating a FIFO queue. If true, the queue name must end with .fifo suffix."
  type        = bool
  default     = false
}

variable "content_based_deduplication" {
  description = "Enables content-based deduplication for FIFO queues."
  type        = bool
  default     = false
}

variable "deduplication_scope" {
  description = "Specifies whether message deduplication occurs at the message group or queue level. Valid values: messageGroup, queue."
  type        = string
  default     = null
}

variable "fifo_throughput_limit" {
  description = "Specifies whether the FIFO queue throughput quota applies to the entire queue or per message group. Valid values: perQueue, perMessageGroupId."
  type        = string
  default     = null
}

variable "visibility_timeout_seconds" {
  description = "The visibility timeout for the queue. An integer from 0 to 43200 (12 hours)."
  type        = number
  default     = 30
}

variable "message_retention_seconds" {
  description = "The number of seconds Amazon SQS retains a message. Integer from 60 (1 minute) to 1209600 (14 days)."
  type        = number
  default     = 345600 # 4 days
}

variable "max_message_size" {
  description = "The limit of how many bytes a message can contain. An integer from 1024 (1 KB) to 262144 (256 KB)."
  type        = number
  default     = 262144 # 256 KB
}

variable "delay_seconds" {
  description = "The time in seconds that the delivery of all messages in the queue will be delayed. An integer from 0 to 900 (15 minutes)."
  type        = number
  default     = 0
}

variable "receive_wait_time_seconds" {
  description = "The time for which a ReceiveMessage call will wait for a message to arrive (long polling). An integer from 0 to 20."
  type        = number
  default     = 0
}

variable "policy" {
  description = "The JSON policy for the SQS queue."
  type        = string
  default     = null
}

variable "kms_master_key_id" {
  description = "The ID of an AWS-managed customer master key (CMK) for Amazon SQS or a custom CMK."
  type        = string
  default     = null
}

variable "kms_data_key_reuse_period_seconds" {
  description = "The length of time, in seconds, for which Amazon SQS can reuse a data key. An integer from 60 (1 minute) to 86400 (24 hours)."
  type        = number
  default     = 300
}

variable "sqs_managed_sse_enabled" {
  description = "Boolean to enable server-side encryption (SSE) of message content with SQS-owned encryption keys."
  type        = bool
  default     = true
}

# Dead Letter Queue Configuration
variable "create_dlq" {
  description = "Whether to create a dead-letter queue for the main queue."
  type        = bool
  default     = false
}

variable "dlq_name" {
  description = "Name of the dead-letter queue. If not provided, it will be derived from the main queue name."
  type        = string
  default     = null
}

variable "dlq_message_retention_seconds" {
  description = "The number of seconds Amazon SQS retains a message in the DLQ."
  type        = number
  default     = 1209600 # 14 days
}

variable "max_receive_count" {
  description = "The number of times a message is received before being moved to the DLQ."
  type        = number
  default     = 3
}

variable "dlq_kms_master_key_id" {
  description = "The ID of an AWS-managed CMK for the DLQ. If null, inherits from main queue settings."
  type        = string
  default     = null
}

variable "dlq_sqs_managed_sse_enabled" {
  description = "Boolean to enable SSE for the DLQ. If null, inherits from main queue settings."
  type        = bool
  default     = null
}

# Redrive Allow Policy
variable "redrive_allow_policy" {
  description = "The JSON policy to set up the Dead Letter Queue redrive permission."
  type        = string
  default     = null
}

# Tags
variable "tags" {
  description = "A map of tags to assign to the queue."
  type        = map(string)
  default     = {}
}

variable "dlq_tags" {
  description = "Additional tags to assign to the DLQ. Merged with the main tags."
  type        = map(string)
  default     = {}
}
