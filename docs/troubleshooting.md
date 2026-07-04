# Troubleshooting Guide

### 1. Pod is in `CrashLoopBackOff` — what do you check?
Start with `kubectl logs` (add `--previous` if it already restarted) to see why it died. Then `kubectl describe pod` for events — OOMKilled, failed probes, image pull errors. Finally check that ConfigMaps/Secrets/env vars are actually reaching the container the way the app expects.

---

### 2. Deployment succeeds but the app isn't reachable — what do you check?
Work outward from the pod: does the Service have matching Endpoints (empty endpoints usually means a label selector mismatch)? Does the container port match the Service's `targetPort`? Then check Ingress rules, and finally NetworkPolicies or firewall rules that might be silently dropping traffic.

---

### 3. Readiness vs Liveness probe?
Readiness controls whether traffic gets sent to the pod. Liveness controls whether the pod gets restarted. A failing readiness probe just pulls the pod out of rotation; a failing liveness probe kills it.

---

### 4. Docker build works locally but fails in the pipeline — why?
Almost always an environment difference: missing build-time secrets/env vars that exist locally but not in CI, or paths that resolve differently because of `.dockerignore` excluding something the build actually needs.

---

### 5. Pipeline fails during the Docker build step — what do you check?
Read the actual build logs first — most failures are self-explanatory there. Then check registry auth/permissions (push failures often look like build failures), and rule out disk space or a stuck Docker daemon on the runner.

---

### 6. Certificate renewal failed — what do you check?
cert-manager logs first — they usually say exactly why (DNS-01 or HTTP-01 challenge failure). Then verify the DNS record actually points where it should and that Ingress is routing the ACME challenge path correctly.

---

### 7. Ingress returns 502/504 — what do you check?
502 usually means the backend pod isn't healthy or isn't listening on the port Ingress expects. 504 usually means it's up but too slow or something along the path is timing out. Check pod health, Service endpoints, and that the target port actually matches the container.

---

### 8. Vendor SFTP to port 22 times out — what do you check?
Work through it in order: is the VM actually running, does the security group/firewall allow inbound TCP 22 from that source, and is sshd actually running and listening on the box.

---

### 9. Terraform plan wants to recreate the cluster — what do you check?
Don't just apply — read the plan diff carefully to see which attribute triggered it (some fields are immutable and force a replace). Check whether anyone changed things manually outside Terraform (state drift), and confirm the state file itself is accurate before touching anything.

---

### 10. How would you safely upgrade AKS/EKS/GKE?
Back up first. Upgrade the control plane one minor version at a time — never skip versions. Roll node pools afterward, ideally with surge/rolling replacement so nothing goes fully down. Validate on a non-prod cluster or workload first, and watch cluster health closely through the whole process.

---

### 11. Frontend loads but backend API calls fail — what do you check?
Open the browser dev tools network tab first — it'll usually tell you immediately whether it's CORS, a wrong API URL, a 5xx, or a network-level failure. Then confirm the backend is actually up, the frontend's env var for the API URL is correct, CORS is configured for that origin, and Ingress/load balancer routing is sending requests where you think.

---

### 12. Backend pod runs but DB connection times out — what do you check?
Confirm the database itself is up and reachable, then work through network path: firewall rules, VPC peering/private connectivity if it's a managed DB, and finally the actual host/port/credentials the app is using — a lot of these turn out to be a wrong hostname or a secret that never got mounted.

---

### 13. Private DNS isn't resolving the database hostname — what do you check?
Check the private DNS zone is configured and linked to the right VNet/VPC, then confirm resolution from inside the pod itself with `nslookup` or `dig` — don't assume it matches what resolves from your laptop.

---

### 14. How would you rotate database credentials safely?
Create the new credentials without deleting the old ones yet. Update the Secret (or Secret Manager) with the new values, roll out the backend pods to pick them up, and verify the app actually connects successfully before revoking the old credentials.

---

### 15. Secrets got committed to GitHub — what do you do?
Rotate everything exposed immediately — assume it's compromised the moment it's pushed, don't wait to investigate first. Strip it from git history (not just a new commit removing it), push updated credentials to wherever the app actually reads them from, move to GitHub Secrets or a proper secret manager going forward, and check access logs for anything that used the leaked credentials before rotation.