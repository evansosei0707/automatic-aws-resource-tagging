resource "aws_ssm_document" "auto_tagging" {
  name            = "${var.project_name}-remediation-document"
  document_type   = "Automation"
  document_format = "YAML"

  content = <<DOC
description: "Auto-tagging remediation for non-compliant resources"
schemaVersion: "0.3"
assumeRole: "${var.ssm_role_arn}"
parameters:
  ResourceId:
    type: "String"
    description: "ID of the resource to be tagged"
  AutomationAssumeRole:
    type: "String"
    description: "(Optional) The ARN of the role that allows Automation to perform the actions on your behalf."
    default: ""
mainSteps:
  - name: "InvokeAutoTaggingLambda"
    action: "aws:invokeLambdaFunction"
    inputs:
      FunctionName: "${var.lambda_function_arn}"
      Payload: "{\"ResourceId\": \"{{ResourceId}}\"}"
DOC

  tags = {
    Name = "${var.project_name}-remediation-document"
  }
}
