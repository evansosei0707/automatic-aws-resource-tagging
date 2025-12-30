# 📌 Project 4: Automated AWS Resource Tagging & Compliance Enforcement

## Overview

This project implements an **automated, production-grade AWS resource tagging enforcement system** using **AWS Config**, **AWS Systems Manager Automation**, and **AWS Lambda**.

The goal is to ensure that all supported AWS resources consistently carry mandatory organizational tags for:

* **Cost allocation**
* **Security & ownership**
* **Operational governance**
* **Audit & compliance**

The solution automatically **detects non-compliant resources** and **remediates them without human intervention**, following AWS-recommended best practices.

---

## Architecture Summary

### High-Level Flow

```
AWS Resource Created (EC2, S3, etc.)
→ AWS Config evaluates required-tags rule
→ Resource marked NON_COMPLIANT
→ AWS Config triggers remediation
→ SSM Automation Document executes
→ Lambda function applies missing tags
→ AWS Config re-evaluates
→ Resource becomes COMPLIANT
```

---

## AWS Services Used

| Service                                   | Purpose                               |
| ----------------------------------------- | ------------------------------------- |
| AWS Config                                | Monitors resource compliance          |
| AWS Config Managed Rule (`required-tags`) | Detects missing required tags         |
| AWS Systems Manager (SSM) Automation      | Native remediation mechanism          |
| AWS Lambda                                | Applies missing tags programmatically |
| IAM                                       | Permissions and execution roles       |
| Amazon S3                                 | AWS Config delivery channel           |
| Amazon CloudWatch Logs                    | Logging and observability             |
| Amazon SNS (optional)                     | Compliance notifications              |

---

## Required Tags (Example)

These tags are **mandatory** for all supported resources:

| Key         | Example Value |
| ----------- | ------------- |
| Environment | Production    |
| Owner       | DevOps        |
| Project     | AutoTagging   |
| CostCenter  | Shared        |

> ⚠️ **Important Note**
> The AWS Config `required-tags` rule **only validates tag keys**, not values.
> Default or derived values are applied by the Lambda remediation logic.

---

## Prerequisites

Before deployment:

* An AWS account with **administrative permissions**
* AWS Config enabled in the target region
* Terraform CLI (or equivalent IaC tool)
* Python 3.9+ (for Lambda runtime)

---

## Core Components & Responsibilities

### 1️⃣ AWS Config Setup

AWS Config is responsible for **continuously evaluating resource compliance**.

Terraform must provision:

* Configuration Recorder
* Delivery Channel (S3 bucket)
* Recording enabled for supported resource types

---

### 2️⃣ AWS Config Rule – `required-tags`

A **managed AWS Config rule** is used to detect missing tags.

**Rule characteristics:**

* Rule name: `required-tags`
* Trigger type: Configuration changes
* Parameters:

  * Required tag keys only (no values enforced)

---

### 3️⃣ Remediation Strategy (Industry Standard)

AWS Config remediation is implemented using **SSM Automation**, not direct Lambda invocation.

**Why this approach:**

* Native AWS Config integration
* Built-in retries and failure handling
* Auditability and execution history
* Production best practice

---

### 4️⃣ SSM Automation Document

The Automation document:

* Is triggered automatically when a resource becomes **NON_COMPLIANT**
* Invokes a Lambda function with the resource ARN
* Passes context from AWS Config to Lambda

The document:

* Must support `RESOURCE_ID` / `RESOURCE_ARN` input
* Must be associated with the Config rule as a remediation action

---

### 5️⃣ Lambda Auto-Tagging Function

The Lambda function performs **idempotent remediation**.

#### Responsibilities

* Receive resource details from SSM Automation
* Identify existing tags
* Compare against required tags
* Apply missing tags only
* Log actions and errors

#### Key Implementation Details

* Runtime: Python 3.9
* Uses `resourcegroupstaggingapi`
* Gracefully skips unsupported resource types
* Prevents infinite remediation loops by checking existing tags

---

### 6️⃣ IAM Roles & Permissions

#### Lambda Execution Role

Must include permissions for:

* `resourcegroupstaggingapi:TagResources`
* `resourcegroupstaggingapi:GetResources`
* Service-specific tagging permissions (EC2, S3, etc.)
* CloudWatch Logs access

#### SSM Automation Role

Must allow:

* `lambda:InvokeFunction`
* `iam:PassRole`

#### AWS Config Role

Must allow:

* `ssm:StartAutomationExecution`
* Access to delivery channel resources

---

## Terraform Deployment Expectations

The Infrastructure as Code implementation must provision:

1. AWS Config recorder & delivery channel
2. Required S3 bucket for Config snapshots
3. Managed Config rule (`required-tags`)
4. SSM Automation document
5. Lambda function + IAM role
6. Remediation configuration linking Config → SSM
7. CloudWatch log groups
8. Optional SNS topic for alerts

**Important:**
Terraform must ensure **correct dependency ordering**, especially:

* Config recorder before rules
* Lambda before SSM document
* SSM document before remediation association

---

## Testing & Validation

### 1️⃣ Create a Non-Compliant Resource

Example:

* Launch an EC2 instance **without required tags**
* Or create an untagged S3 bucket

---

### 2️⃣ Verify Detection

* Navigate to **AWS Config → Rules**
* Confirm the resource is marked **NON_COMPLIANT**

---

### 3️⃣ Verify Remediation

* Check **SSM Automation executions**
* Confirm successful execution
* Inspect the resource tags

---

### 4️⃣ Confirm Compliance

* AWS Config should re-evaluate
* Resource status should change to **COMPLIANT**

---

## Observability & Monitoring

* Lambda logs stored in CloudWatch
* SSM Automation execution history retained
* Optional SNS notifications for:

  * Non-compliant detection
  * Successful remediation
  * Failed remediation attempts

---

## Design Principles Followed

* **Idempotent remediation**
* **Least-privilege IAM**
* **Native AWS integrations**
* **Auditability and traceability**
* **Production-first architecture**

---

## Known Limitations

* Not all AWS services support tagging
* `required-tags` validates keys only
* Default tag values may need customization per environment

---

## Cleanup & Teardown

Terraform destroy must:

* Disable AWS Config recorder
* Remove remediation associations
* Delete SSM documents
* Remove Lambda and IAM resources
* Empty and delete Config S3 bucket

---

## Summary

This project demonstrates a **real-world AWS governance pattern** used by platform and security teams to enforce tagging standards automatically and at scale.

It is:

* Production-ready
* Fully auditable
* Infrastructure-as-Code driven
* Aligned with AWS best practices