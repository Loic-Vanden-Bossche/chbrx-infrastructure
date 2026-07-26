# Codex project guidance

## Project overview

This repository provisions the CHBRX platform with Terraform:

- `init_backend/` creates the Scaleway object-storage bucket used for Terraform state.
- `infrastructure/` manages the Kubernetes platform through the Kubernetes and Helm providers.
- `infrastructure/modules.tf` composes networking, ingress, certificates, storage, monitoring, analytics, and GitHub Actions runner modules.
- `.github/workflows/check-and-deploy.yml` is the source of truth for CI validation and deployment behavior.
- `runner.Dockerfile` builds the self-hosted GitHub Actions runner image.

Terraform `>= 1.15.8` is required.

## Working conventions

- Keep changes narrowly scoped to the requested infrastructure component.
- Preserve the existing module layout and use snake_case for Terraform identifiers.
- Put component-specific resources and variables in their existing subdirectory.
- Declare new providers in `infrastructure/terraform.tf` and configure them in `infrastructure/providers.tf`.
- Add explicit `depends_on` only when Terraform cannot infer the dependency from references.
- Run `terraform fmt` on every changed Terraform file.
- Do not edit generated `.terraform/` content or Terraform state files.
- Do not commit `.tfvars`, kubeconfig files, credentials, tokens, certificates, plan files, or state.
- Never print the contents of local `*.tfvars`, kubeconfig, state, or secret-bearing environment variables.

## Validation

Match the CI checks for changes under `infrastructure/`:

```sh
terraform -chdir=infrastructure fmt -check -diff -recursive
terraform -chdir=infrastructure init
terraform -chdir=infrastructure validate -no-color
terraform -chdir=infrastructure plan -no-color -input=false
```

Notes:

- `init`, `validate`, and `plan` may require network access, Scaleway credentials, all required `TF_VAR_*` values, and a working Kubernetes context.
- If those dependencies are unavailable, still run the formatting check and report exactly which checks were skipped or failed.
- For backend-bootstrap changes, run the equivalent commands with `-chdir=init_backend` and supply sensitive values through an ignored local variable file or `TF_VAR_*` environment variables.
- `tflint` is not part of the current CI workflow; use it only when explicitly requested or after the project adopts a checked-in configuration.

## Deployment safety

- Treat `terraform apply`, `terraform destroy`, state mutation, imports, and provider-side changes as production-impacting actions.
- Do not run any of those actions unless the user explicitly requests the exact operation and target.
- Review a saved or displayed plan before an apply.
- A push to `main` that changes `infrastructure/**` triggers an automatic `terraform apply`; call out this consequence before committing, pushing, or merging such changes.
- Pull requests run formatting, initialization, validation, and planning only.

## Review checklist

- Confirm formatting passes.
- Check provider and chart version changes for compatibility and upgrade impact.
- Inspect namespace, ingress, certificate, persistent-volume, and secret changes for replacement or downtime risk.
- Ensure every new root input has a typed variable with a useful description and is wired through CI when required.
- Summarize validation results and any expected resource additions, updates, replacements, or deletions.
