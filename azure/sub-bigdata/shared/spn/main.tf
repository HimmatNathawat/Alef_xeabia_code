locals {
  service_principals = [
    # Newly added SPs
    "alef-data-validation",
    "bi-tableau-workbook",
    "Principal-pbi",
    "BI_Platform",
    "alef_principal_bi_datasource"
  ]
}

module "alef_data_platform" {
  source        = "../../../../module/azure/spn"
  name          = "alef-data-platform"
}

module "alef_nextgen_data_platform" {
  source        = "../../../../module/azure/spn"
  name          = "alef-nextgen-data-platform"
}

module "alef_data_airflow" {
  source        = "../../../../module/azure/spn"
  name          = "alef-data-airflow"
}

module "alef_data_schema_on_fly" {
  source        = "../../../../module/azure/spn"
  name          = "alef-data-schema-on-fly"
}

module "alef_data_monitoring" {
  source        = "../../../../module/azure/spn"
  name          = "alef-data-monitoring"
}

module "alef_kafka_splunk_connector" {
  source        = "../../../../module/azure/spn"
  name          = "alef-kafka-splunk-connector"
}

module "alef_nextgen_data_connector" {
  source        = "../../../../module/azure/spn"
  name          = "alef-nextgen-data-connector"
}

module "alef_http_event_receiver" {
  source        = "../../../../module/azure/spn"
  name          = "alef-http-event-receiver"
}

module "alef_data_connector_akka_streams" {
  source        = "../../../../module/azure/spn"
  name          = "alef-data-connector-akka-streams"
}

module "alef_data_products" {
  source        = "../../../../module/azure/spn"
  name          = "alef-data-products"
}

module "data_comparison" {
  source        = "../../../../module/azure/spn"
  name          = "DataComparison"
}

module "service_principals" {
  source   = "../../../../module/azure/spn"
  for_each = toset(local.service_principals)

  name = each.value
}
