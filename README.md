# Prowler Docker Security Project

## Project Overview

For my IA462 Open-Source Docker Project,  Prowler
5.55.0 was selected, it is an open-source security assessment tool used to identify
security misconfigurations in cloud environments.

Prowler was chosen because it allowed me to apply concepts from
previous assignments using AWS,
Terraform, and cloud security.

Prowler was built using its original Dockerfile and ran it
through Docker in Ubuntu WSL. After verifying that Prowler
successfully ran as a non-root user, Syft was used to generate
a Software Bill of Materials (SBOM). Trivy and Grype
assessed the security of the container image. The
original Dockerfile unchanged and documented the unresolved
security findings.

To demonstrate Prowler's functionality, AI-assisted
Terraform configuration was used to create a small AWS test
environment consisting of:

- Virtual Private Cloud (VPC)
- Unattached security group
- IAM scanner role
- IAM permissions policy

The scanner role used restricted, read-only permissions
to follow the principle of least privilege.

security groups were configured to allow SSH traffic 
from any IPv4 address. Prowler identified this as a high-severity security misconfiguration.

Terraform was then used to remove the unrestricted SSH rule
and ran the same Prowler assessment again. The check passed,
confirming that the configuration issue had been resolved.
After completing the assessment, the terraform managed resources were destroyed.



## Supporting Documentation

- [Troubleshooting](TROUBLESHOOTING.md)
- [Security Assessment Evidence](evidence/)
- [Screenshots](screenshots/)
- [Terraform Configuration](terraform/)
- [IAM Policies](policies/)

## Project Limitations

The original container image contains unresolved security
findings. Additionally, the AWS assessment tested one
specific security configuration and does not establish
that the entire AWS account is secure.

## Original Open-Source Project

- **Project:** Prowler
- **Version:** 5.55.0
- **Repository:** https://github.com/prowler-cloud/prowler

## Reflection

Throughout this project, I applied several concepts from previous IA462 assignments to an existing open-source security
tool. Using Docker allowed me to build and run Prowler in a consistent environment without installing all of its
dependencies directly on my operating system. One of the main challenges I encountered was troubleshooting the temporary
filesystem storage limitation while running Syft.

My goal with Terraform was to build a simple AWS architecture that could be easily deployed, modified, and destroyed. I
wanted to demonstrate a practical use case for Prowler by intentionally creating an insecure security group
configuration, identifying the issue through a security assessment, and correcting it using Terraform. Running Prowler
again allowed me to verify that the remediation was successful.

This project helped strengthen my understanding of container security, vulnerability assessment, infrastructure as code
and least privilege. It also demonstrated how open-source security tools can be used alongside existing infrastructure
management tools to identify and address security misconfigurations.