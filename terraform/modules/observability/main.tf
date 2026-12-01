resource "oci_logging_log_group" "platform" {
  compartment_id = var.compartment_ocid
  display_name   = "platform-logs"
  description    = "Log group for platform services"
}

resource "oci_monitoring_alarm" "node_cpu" {
  compartment_id        = var.compartment_ocid
  display_name          = "oke-node-pool-high-cpu"
  is_enabled            = var.is_enabled
  metric_compartment_id = var.compartment_ocid
  namespace             = "oci_computeagent"
  query                 = "CpuUtilization[1m].mean() > ${var.cpu_threshold}"
  severity              = "CRITICAL"
  pending_duration      = "PT5M"

  destinations = [var.alarm_topic_id]

  body = "OKE worker node pool CPU utilization exceeded ${var.cpu_threshold}% for 5 minutes."
}
