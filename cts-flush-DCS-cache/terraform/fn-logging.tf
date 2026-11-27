##########################################################
# Create Log Group
##########################################################
resource "opentelekomcloud_lts_group_v2" "LogGroup" {
  group_name  = format("%s_%s", var.prefix, "log_group")
  ttl_in_days = 1

  tags = {
    "app_group" = var.tag_app_group
  }
}

##########################################################
# Create Log Stream for fn_dcs_update
##########################################################
resource "opentelekomcloud_lts_stream_v2" "log_stream_fn_dcs_flush" {
  group_id    = opentelekomcloud_lts_group_v2.LogGroup.id
  stream_name = format("%s_%s_%s", var.prefix, "fn_dcs_flush", "log_stream")

  tags = {
    "app_group" = var.tag_app_group
  }
}

##########################################################
# Create Log Stream for fn_dcs_get
##########################################################
resource "opentelekomcloud_lts_stream_v2" "log_stream_fn_dcs_get" {
  group_id    = opentelekomcloud_lts_group_v2.LogGroup.id
  stream_name = format("%s_%s_%s", var.prefix, "fn_dcs_get", "log_stream")

  tags = {
    "app_group" = var.tag_app_group
  }
}

##########################################################
# Create Log Stream for fn_dcs_set
##########################################################
resource "opentelekomcloud_lts_stream_v2" "log_stream_fn_dcs_set" {
  group_id    = opentelekomcloud_lts_group_v2.LogGroup.id
  stream_name = format("%s_%s_%s", var.prefix, "fn_dcs_set", "log_stream")

  tags = {
    "app_group" = var.tag_app_group
  }
}

output "LOG_GROUP_ID" {
  value = opentelekomcloud_lts_group_v2.LogGroup.id
}

output "LOG_STREAM_FN_DCS_FLUSH_ID" {
  value = opentelekomcloud_lts_stream_v2.log_stream_fn_dcs_flush.id
}

output "LOG_STREAM_FN_DCS_GET_ID" {
  value = opentelekomcloud_lts_stream_v2.log_stream_fn_dcs_get.id
}

output "LOG_STREAM_FN_DCS_SET_ID" {
  value = opentelekomcloud_lts_stream_v2.log_stream_fn_dcs_set.id
}
