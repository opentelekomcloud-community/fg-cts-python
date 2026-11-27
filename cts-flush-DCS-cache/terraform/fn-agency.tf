
##########################################################
# Agency for FunctionGraph
# Attention: Creating agency will take some time.
# Calls to function after creating agency will fail until
# agency is set up.
##########################################################
resource "opentelekomcloud_identity_agency_v3" "agency" {
  # depends_on            = [opentelekomcloud_identity_role_v3.role]
  delegated_domain_name = "op_svc_cff"

  name        = format("%s-agency", var.prefix)
  description = "Agency for FunctionGraph"

  project_role {
    all_projects = true
    # project      = var.OTC_SDK_PROJECTNAME
    roles = [
      "VPC FullAccess"
    ]
  }

}