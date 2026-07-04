# Future improvements

This document lists improvements worth making beyond the current setup. A few things are already done well — Terraform state is remote in GCS, GtiOps with ArgoCD and GKE runs with private nodes. The items below build on that foundation.

---

## 1. Secret management with HashiCorp Vault
Secrets currently live as base64 values in Kubernetes manifests and `config.yml` — that's encoding, not encryption, and there's no rotation or audit trail. Moving to Vault (or GCP Secret Manager) lets the app pull short-lived secrets at runtime via the Kubernetes auth method, with one place to rotate and audit access. This removes secrets from git entirely and reduces the "committed a password" risk.

## 2. Runtime configuration instead of image-baked config
Right now even a small config change means a full rebuild, push, and redeploy. Loading config from a mounted ConfigMap/Secret at container start — paired with the existing `configmap.reloader` annotation — means a change only needs a pod restart. Faster iteration, fewer unnecessary builds, and less drift between image and running config.

## 3. Image and code vulnerability scanning (Trivy + SonarQube)
Images currently get built and pushed with no check on what's inside them, and there's no quality gate beyond `go vet`/`npm run lint`. Adding a `Scan` stage — Trivy on the image, SonarQube on the source — catches known CVEs and risky code before deploy instead of after. Reduces the risk of shipping known-vulnerable dependencies unnoticed.

## 4. Monitoring and alerting (Prometheus, Grafana, Loki, Alertmanager)
The only current signal that something's wrong is a crash loop or a user complaint — no metrics, no log aggregation, no alerting. Deploying kube-prometheus-stack plus Loki gives one dashboard for metrics and logs, with Alertmanager (or a simple webhook script as a stopgap) routing alerts to Slack. Cuts incident detection time from "someone notices" to "we get paged."

## 5. Backup and disaster recovery
There's no backup strategy for Cloud SQL today — if the instance were lost, so is the data. Enabling automated daily backups with point-in-time recovery, plus a quarterly test restore to confirm it actually works, removes "we lost the database" as an unrecoverable failure. An untested backup isn't a real backup.

## 6. Canary deployments
Deploys currently roll out to all pods at once, so a bad release hits every user until someone notices and rolls back. Argo Rollouts or Flagger can shift traffic gradually (10% → 50% → 100%) gated on Prometheus metrics, catching regressions before full rollout. Pairs naturally with the monitoring work above.

## 7. Cost optimization with ARM-based nodes
Node pools run on standard x86 today, which costs more per vCPU than ARM for compute-only workloads. Building multi-arch images and adding an ARM node pool (e.g. Tau T2A) for stateless services can save 20-40% on comparable compute. Roll out gradually and watch for regressions before committing further.

## 8. Network policies
Any pod can currently reach any other pod by default — nothing stops a compromised pod from hitting Postgres directly, bypassing the backend. Default-deny NetworkPolicies per namespace, with explicit allows for the paths that actually need to exist (frontend → backend → postgres), close that gap. Limits lateral movement if any one service is compromised.

## 9. Production approval gates
Dev branches deploy automatically on push, which is fine for dev — but the same pattern shouldn't apply once production exists. A GitHub Environment with required reviewers adds a manual checkpoint before the highest-stakes deploy, without slowing down dev or staging at all.