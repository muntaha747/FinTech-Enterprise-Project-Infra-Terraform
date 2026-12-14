output "kafka_bootstrap_brokers" {
  description = "Kafka TLS URL for the pods (KAFKA_BOOTSTRAP_SERVERS)"
  value       = module.msk_cluster.bootstrap_brokers_tls
}