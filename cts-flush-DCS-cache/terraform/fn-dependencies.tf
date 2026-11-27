resource "opentelekomcloud_fgs_dependency_version_v2" "dependencies" {
  name    = format("%s_%s", var.prefix, "fn_dependencies")
  runtime = var.PYTHON_RUNTIME
  file    = filebase64("${path.module}/../fn_dependencies/dist/code.zip")
  description = format("Dependencies for %s", var.prefix)
}
