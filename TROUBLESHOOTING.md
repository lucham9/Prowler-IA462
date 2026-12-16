# Troubleshooting from my manual execution

## Syft ran out of temporary space

Syft failed with `no space left on device` while extracting image layers into
`/tmp/stereoscope-*`. I initially freed approximately 30 GB of Windows storage,
but retrying still failed. I compared the filesystems:

```bash
df -h /tmp "$HOME" /mnt/c
```

The problem was the 2 GB limit on `/tmp`, not simply free Windows storage.
I investigated the WSL storage settings and then used a temporary directory in
my Linux home directory:

```bash
mkdir -p ~/syft-temp
TMPDIR="$HOME/syft-temp" syft docker:prowler:upstream
TMPDIR="$HOME/syft-temp" syft docker:prowler:upstream -o spdx-json > evidence/manual/sbom.spdx.json
```

This redirected extraction away from the limited `/tmp` filesystem and allowed
the SPDX SBOM to be generated. Screenshots 05–08 cover the error and investigation.

## Ubuntu could not locate the Windows AWS profiles

The Windows and Ubuntu AWS CLIs initially used different configuration locations.
I found the existing Windows profiles with:

```bash
aws.exe configure list-profiles
```

AWS then returned a NoRegion error. I set Ohio on the Windows profile:

```bash
aws.exe configure set region us-east-2 --profile ia462-sandbox
```

I configured the Ubuntu profile to obtain temporary credentials through the
Windows CLI, and set its region too:

```bash
aws configure set credential_process "aws.exe configure export-credentials --profile ia462-sandbox --format process" --profile ia462-sandbox
aws configure set region us-east-2 --profile ia462-sandbox
export AWS_PROFILE=ia462-sandbox
```

Screenshots 10–12 cover discovery, the region error and the identity check.

## Security findings remained after the build

The image built and ran, but the software scans still reported vulnerabilities.
Grype found 332 matches, including eight Critical matches for `libcurl4t64`
marked `won't fix`. It listed 63 matches with fixes available. Trivy flagged
potential secrets in bundled dependencies; I did not confirm active credentials.

I retained the original developers' Dockerfile and documented these limitations.
A successful build, non-root execution and an AWS PASS do not mean the image
or the whole AWS account is secure. I did not suppress the results or claim
that the remaining findings had been repaired.
