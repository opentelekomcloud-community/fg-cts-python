##########################################################
# Python event function to get DCS cache
##########################################################
resource "opentelekomcloud_fgs_function_v2" "fn_dcs_get" {

  name = format("%s_%s", var.prefix, "fn_dcs_get")
  app  = "default"

  handler = "src/index.handler"
  initializer_handler = "src/index.initializer"
  initializer_timeout = 60

  runtime = var.PYTHON_RUNTIME

  agency = opentelekomcloud_identity_agency_v3.agency.name

  code_type     = "zip"
  func_code     = filebase64(format("${path.module}/../fn_dcs_get/dist/%s", "code.zip"))
  code_filename = basename("code.zip")

  depend_list = [
    opentelekomcloud_fgs_dependency_version_v2.dependencies.version_id
  ]

  lifecycle {
    replace_triggered_by = [
      opentelekomcloud_fgs_dependency_version_v2.dependencies
    ]
  }

  description      = "Get data from DCS"
  memory_size      = 128
  timeout          = 30
  max_instance_num = 10
  enable_dynamic_memory = true

  log_group_id   = opentelekomcloud_lts_group_v2.LogGroup.id
  log_group_name = opentelekomcloud_lts_group_v2.LogGroup.group_name

  log_topic_id   = opentelekomcloud_lts_stream_v2.log_stream_fn_dcs_get.id
  log_topic_name = opentelekomcloud_lts_stream_v2.log_stream_fn_dcs_get.stream_name

  enable_lts_log = true
  lts_custom_tag = {
    "fn" = "fn_dcs_get"
  }

  # set some environment variables
  user_data = jsonencode({
    "DCS_HOST" : var.DCS_HOST,
    "DCS_PORT" : var.DCS_PORT,
    "DCS_NAMESPACE" : var.DCS_NAMESPACE,
    "DCS_PASSWORD" : var.DCS_PASSWORD
  })
  # encrypted_user_data = jsonencode({
  #   "DCS_PASSWORD" : var.DCS_PASSWORD
  # })

  network_id = var.NETWORK_ID
  vpc_id     = var.VPC_ID

  tags = {
    "app_group" = var.tag_app_group
  }

}

output "FN_DCS_GET_URN" {
  value = opentelekomcloud_fgs_function_v2.fn_dcs_get.urn
}

output "FN_DCS_GET_VERSION" {
  value = opentelekomcloud_fgs_function_v2.fn_dcs_get.version
}
