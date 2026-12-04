# Uniqush for Docker release notes

## v2026.12.1

This release packages [Uniqush 2.12.0](https://github.com/uniqush/uniqush-push/releases/tag/2.12.0) for `linux/amd64` as `beevelop/uniqush:v2026.12.1`. The Ubuntu 26.04 runtime base includes the `perl-base` security update to `5.40.1-7ubuntu0.5`.

### Upgrade from 2.7.0

Back up Redis and keep the existing data volume attached. Update FCM or GCM provider registrations to use Firebase HTTP v1 credentials and review the APNs HTTP/2 requirements. After upgrading all Uniqush instances, run `/rebuildsubscriberindex` once, then use `/checkdb` to verify the result. [Upgrade instructions](README.md#upgrading-from-270)

After deploying the versioned image, query `/version` to confirm Uniqush 2.12.0 and `/health` to verify Redis connectivity.
