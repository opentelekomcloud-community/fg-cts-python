# Terraform configuration for testing CTSevent
 
resource "opentelekomcloud_fgs_event_v2" "test_event_allowed" {
  function_urn = opentelekomcloud_fgs_function_v2.fn_dcs_flush.urn
  name         = "test-flush-dcs-cache"

  content = base64encode(jsonencode(
    {
      "cts": {
        "request": {},
        "trace_id": "5166333e-e41e-11f1-9cf1-93d91c21b000",
        "code": 0,
        "trace_name": "updateFunctionCode",
        "resource_type": "Functions",
        "trace_rating": "normal",
        "api_version": "",
        "message": "PUT /v2/${var.OTC_SDK_PROJECTID}/fgs/functions/urn:fss:eu-de:${var.OTC_SDK_PROJECTID}:function:default:${opentelekomcloud_fgs_function_v2.fn_dcs_set.name}:${opentelekomcloud_fgs_function_v2.fn_dcs_set.version}/code, update function[${opentelekomcloud_fgs_function_v2.fn_dcs_set.name}]'s code",
        "source_ip": "62.156.151.4",
        "domain_id": var.OTC_SDK_DOMAIN_ID,
        "service_type": "FunctionGraph",
        "trace_type": "ConsoleAction",
        "project_id": var.OTC_SDK_PROJECTID,
        "read_only": false,
        "response": {},
        "resource_id": var.OTC_SDK_PROJECTID,
        "trace_status": "normal",
        "operation_id": "UpdateFunctionCode",
        "resource_account_id": "",
        "time": 1795095429090,
        "resource_name": opentelekomcloud_fgs_function_v2.fn_dcs_set.name,
        "record_time": 1795095429090,
        "user": {
          "domain": {
            "name": var.OTC_SDK_DOMAIN_NAME,
            "id": var.OTC_SDK_DOMAIN_ID
          },
          "name": var.TEST_USER_NAME,
          "id": var.TEST_USER_ID
        }
      }
    }

  ))
}



