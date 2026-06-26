# Forgejo Runner Helm Chart <!-- omit from toc -->

> **WARNING**: This chart is at version **v0.0.1**. It has not been widely tested
> or verified in production environments. Use at your own risk and please report
> any issues you encounter so we can improve it.

- [Introduction](#introduction)
- [Prerequisites](#prerequisites)
- [Installing](#installing)
- [Uninstalling](#uninstalling)
- [Configuration](#configuration)
  - [Forgejo URL and Token](#forgejo-url-and-token)
  - [Kubernetes Backend](#kubernetes-backend)
  - [Docker-in-Docker (default)](#docker-in-docker-default)
  - [Labels](#labels)
- [Parameters](#parameters)
  - [Global](#global)
  - [Image](#image)
  - [Forgejo Connection](#forgejo-connection)
  - [Runner Configuration](#runner-configuration)
  - [Kubernetes Backend](#kubernetes-backend-1)
  - [Docker in Docker](#docker-in-docker)
  - [Deployment](#deployment)
  - [Pod](#pod)
  - [Runner Resources](#runner-resources)
  - [Service Account](#service-account)
  - [RBAC](#rbac)
  - [Persistence](#persistence)
  - [Runner Config Overrides](#runner-config-overrides)
- [Obtaining an Offline Registration Token](#obtaining-an-offline-registration-token)

## Introduction

This Helm chart deploys [Forgejo Actions runners](https://code.forgejo.org/forgejo/runner)
on Kubernetes. Each replica runs as a self-contained pod that connects to a Forgejo
instance and executes CI/CD workflows.

The default mode runs Docker-in-Docker (DinD) inside each pod. Alternatively,
you can enable the **Kubernetes backend** which spawns each workflow job as a
separate Pod in the cluster, avoiding the need for privileged DinD containers.

## Prerequisites

- Kubernetes 1.25+
- Helm 3.12+
- A running Forgejo instance with Actions enabled (v1.21+)
- An [offline registration token](#obtaining-an-offline-registration-token)

## Installing

Create a `values.yaml` with at minimum your Forgejo URL and token:

```yaml
forgejo:
  url: "https://forgejo.example.com"
  existingSecret: "my-runner-secret"
  existingSecretKey: "token"
```

Or let the chart create a secret (you will need to patch it with your real token
after installation — see the NOTES displayed after install):

```yaml
forgejo:
  url: "https://forgejo.example.com"
```

Install the chart:

```sh
helm install forgejo-runner ./forgejo-runner-helm -f values.yaml
```

## Uninstalling

```sh
helm uninstall forgejo-runner
```

## Configuration

### Forgejo URL and Token

The most important settings are `forgejo.url` and the runner token.

```yaml
forgejo:
  url: "https://forgejo.example.com"
  existingSecret: "runner-token-secret"
  existingSecretKey: "token"
```

### Kubernetes Backend

To run jobs as Kubernetes Pods instead of Docker containers:

```yaml
kubernetesBackend:
  enabled: true
  namespace: "forgejo-runners"

serviceAccount:
  create: true

rbac:
  create: true
```

The runner needs a ServiceAccount with permission to create Pods, Secrets and
ConfigMaps in the target namespace.

### Docker-in-Docker (default)

When `kubernetesBackend.enabled` is `false` (default), each runner pod includes a
DinD sidecar. This requires `privileged: true` on the DinD container.

You can configure the DinD image and resources:

```yaml
dind:
  enabled: true
  tag: "28.3.0-dind"
  resources:
    limits:
      memory: 8Gi
      cpu: 4
```

### Labels

Assign labels so your workflows can target specific runners:

```yaml
runner:
  labels:
    - "docker:docker://node:lts"
    - "ubuntu-latest:docker://node:22-bookworm"
```

## Parameters

### Global

| Name | Description | Value |
|------|-------------|-------|
| `global.imageRegistry` | global image registry override | `""` |
| `global.imagePullSecrets` | global image pull secrets override | `[]` |
| `global.storageClass` | global storage class override | `""` |

### Image

| Name | Description | Value |
|------|-------------|-------|
| `image.registry` | image registry for the Forgejo runner | `code.forgejo.org` |
| `image.repository` | image repository for the Forgejo runner | `forgejo/runner` |
| `image.tag` | image tag (defaults to appVersion) | `""` |
| `image.digest` | image digest | `""` |
| `image.pullPolicy` | image pull policy | `IfNotPresent` |
| `image.fullOverride` | completely overrides the image | `""` |

### Forgejo Connection

| Name | Description | Value |
|------|-------------|-------|
| `forgejo.url` | URL of the Forgejo instance | `""` |
| `forgejo.existingSecret` | existing secret containing the runner token | `""` |
| `forgejo.existingSecretKey` | key in the existing secret that holds the token | `"token"` |

### Runner Configuration

| Name | Description | Value |
|------|-------------|-------|
| `runner.name` | runner name prefix | `""` |
| `runner.labels` | labels to register the runner with | `[]` |
| `runner.ephemeral` | whether the runner should be ephemeral | `false` |
| `runner.capacity` | number of parallel tasks | `1` |

### Kubernetes Backend

| Name | Description | Value |
|------|-------------|-------|
| `kubernetesBackend.enabled` | enable Kubernetes container backend | `false` |
| `kubernetesBackend.namespace` | namespace for job pods | `""` |
| `kubernetesBackend.configPath` | path to kubeconfig; empty for in-cluster | `""` |

### Docker in Docker

| Name | Description | Value |
|------|-------------|-------|
| `dind.enabled` | enable Docker-in-Docker sidecar | `true` |
| `dind.registry` | DinD image registry | `docker.io` |
| `dind.repository` | DinD image repository | `docker` |
| `dind.tag` | DinD image tag | `28.3.0-dind` |
| `dind.digest` | DinD image digest | `""` |
| `dind.pullPolicy` | DinD image pull policy | `IfNotPresent` |
| `dind.rootless` | use rootless DinD | `false` |
| `dind.uid` | user ID for rootless DinD | `""` |
| `dind.extraArgs` | extra arguments for the Docker daemon | `[]` |
| `dind.resources` | resources for the DinD container | see `values.yaml` |

### Deployment

| Name | Description | Value |
|------|-------------|-------|
| `deployment.replicaCount` | number of runner pods | `2` |
| `deployment.strategy.type` | deployment strategy type | `Recreate` |
| `deployment.strategy.rollingUpdate.maxSurge` | max surge for rolling updates | `25%` |
| `deployment.strategy.rollingUpdate.maxUnavailable` | max unavailable | `0` |
| `deployment.annotations` | deployment annotations | `{}` |
| `deployment.labels` | deployment labels | `{}` |

### Pod

| Name | Description | Value |
|------|-------------|-------|
| `pod.annotations` | pod annotations | `{}` |
| `pod.labels` | pod labels | `{}` |
| `pod.securityContext` | pod security context | `{}` |
| `pod.containerSecurityContext` | container security context | `{}` |
| `pod.priorityClassName` | priority class name | `""` |
| `pod.schedulerName` | scheduler name | `""` |
| `pod.terminationGracePeriodSeconds` | termination grace period | `120` |
| `pod.extraVolumes` | extra volumes | `[]` |
| `pod.extraVolumeMounts` | extra volume mounts | `[]` |
| `pod.extraEnv` | extra environment variables | `[]` |
| `pod.nodeSelector` | node selector | `{}` |
| `pod.tolerations` | tolerations | `[]` |
| `pod.affinity` | affinity | `{}` |
| `pod.topologySpreadConstraints` | topology spread constraints | `[]` |
| `pod.hostAliases` | host aliases | `[]` |

### Runner Resources

| Name | Description | Value |
|------|-------------|-------|
| `resources` | resources for the runner container | see `values.yaml` |

### Service Account

| Name | Description | Value |
|------|-------------|-------|
| `serviceAccount.create` | create a ServiceAccount | `false` |
| `serviceAccount.name` | ServiceAccount name | `""` |
| `serviceAccount.annotations` | ServiceAccount annotations | `{}` |
| `serviceAccount.automountServiceAccountToken` | automount API token | `true` |

### RBAC

| Name | Description | Value |
|------|-------------|-------|
| `rbac.create` | create RBAC Role and RoleBinding | `false` |

### Persistence

| Name | Description | Value |
|------|-------------|-------|
| `persistence.enabled` | enable persistent storage | `false` |
| `persistence.storageClass` | storage class | `""` |
| `persistence.size` | PVC size | `1Gi` |
| `persistence.accessModes` | access modes | `["ReadWriteOnce"]` |
| `persistence.annotations` | PVC annotations | `{}` |

### Runner Config Overrides

| Name | Description | Value |
|------|-------------|-------|
| `customConfig` | raw YAML overrides for runner config | `{}` |

## Obtaining an Offline Registration Token

1. Open your Forgejo instance and navigate to:
   - **Site Admin** → **Actions** → **Runners** → **Create new runner** (for global runners)
   - Or, at org/repo/user level: **Settings** → **Actions** → **Runners** → **Create new runner**
2. Select **Offline registration**
3. Copy the token and store it in a Kubernetes Secret

```sh
kubectl create secret generic my-runner-secret \
  --from-literal=token=YOUR_OFFLINE_TOKEN
```
