# Policy-as-Code Extras (Quick Thesis Experiments)



It is designed for **Windows + Git Bash** (or WSL) and a **kind** cluster, but also works on other local clusters.

## What it adds
1) **Policy corpus admission evaluation** (mixed ALLOWED/DENIED) with CSV + optional chart  
2) **RBAC misconfiguration prevention** (deny RoleBinding/ClusterRoleBinding to cluster-admin in tenant namespaces)  
3) Optional: installs Gatekeeper if missing (non-destructive)


## Run (recommended)
From Git Bash inside the extracted folder:

```bash
bash run_all.sh
```

Outputs will be written to a timestamped folder:

`results_extra_YYYYMMDD_HHMMSS/`

## Notes
- This bundle **does not delete** any existing infrastructure.
- It only adds new Gatekeeper templates/constraints and runs short-lived test resources.
- If you want to remove these extras later, you can delete the constraints/templates applied by the script (see outputs).
