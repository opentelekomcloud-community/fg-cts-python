resource "opentelekomcloud_fgs_trigger_v2" "ctsstrigger" {
  function_urn = opentelekomcloud_fgs_function_v2.fn_dcs_flush.urn
  type         = "CTS"
  status       = "ACTIVE"
  # status = "DISABLED"

  event_data = jsonencode({
    "name" : replace(lower(format("%s_%s", opentelekomcloud_fgs_function_v2.fn_dcs_flush.name,  "flush_dcs_cache_on_redeploy")),"-","_"),
    "operations" : [
      "FunctionGraph:Functions:updateFunctionCode"
    ]
  })


}
