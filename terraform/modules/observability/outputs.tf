output "log_group_id" {
  value       = oci_logging_log_group.platform.id
  description = "OCID of the platform log group."
}

output "alarm_id" {
  value       = oci_monitoring_alarm.node_cpu.id
  description = "OCID of the node CPU alarm."
}

output "test_surface" {
  value = {
    alarm_enabled = oci_monitoring_alarm.node_cpu.is_enabled
    severity      = oci_monitoring_alarm.node_cpu.severity
    query_has_cpu = strcontains(oci_monitoring_alarm.node_cpu.query, "CpuUtilization")
    destinations  = oci_monitoring_alarm.node_cpu.destinations
    alarm_topic   = var.alarm_topic_id
  }
  description = "Literal settings exposed for offline architecture tests."
}
