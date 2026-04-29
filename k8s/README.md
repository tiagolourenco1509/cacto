# Airbyte no GKE — Manifestos Kustomize

## Estrutura

```
k8s/
├── base/                  # Manifests genéricos (qualquer cluster)
│   ├── kustomization.yaml ← versões das imagens ficam AQUI
│   ├── namespace.yaml
│   ├── configmap.yaml
│   ├── secret.yaml
│   ├── rbac.yaml
│   ├── postgres/
│   ├── minio/
│   ├── temporal/
│   ├── bootloader/
│   ├── server/
│   ├── webapp/
│   └── worker/
└── overlays/
    └── gke/               # Sobrescritas específicas do GKE
        ├── kustomization.yaml
        ├── ingress.yaml
        └── patches/
            └── storage-class.yaml
```

## Pré-requisitos

- `kubectl` configurado para o cluster GKE
- `kustomize` v4+ (ou `kubectl apply -k`)
- Cluster GKE com suporte a `standard-rwo` StorageClass

## Deploy inicial

```bash
# 1. Ajuste os segredos em k8s/base/secret.yaml (ou use External Secrets)
# 2. Ajuste o hostname no ingress.yaml

kubectl apply -k k8s/overlays/gke
```

## Atualização de versão (upgrade)

Edite **apenas** o arquivo `k8s/base/kustomization.yaml`, atualizando os campos `newTag`:

```yaml
images:
  - name: airbyte/server
    newTag: 0.XX.YY-alpha     # ← nova versão aqui
  - name: airbyte/webapp
    newTag: 0.XX.YY-alpha
  - name: airbyte/worker
    newTag: 0.XX.YY-alpha
  - name: airbyte/bootloader
    newTag: 0.XX.YY-alpha
```

Também atualize o valor `AIRBYTE_VERSION` no `configmap.yaml`.

Depois:

```bash
# Recriar o Job de bootloader (migrations)
kubectl delete job airbyte-bootloader -n airbyte --ignore-not-found

# Aplicar a nova versão
kubectl apply -k k8s/overlays/gke

# Acompanhar o rollout
kubectl rollout status deployment/airbyte-server -n airbyte
kubectl rollout status deployment/airbyte-worker -n airbyte
kubectl rollout status deployment/airbyte-webapp -n airbyte
```

## Segredos em produção

O arquivo `secret.yaml` com valores em texto é adequado apenas para teste.
Em produção, use uma das opções abaixo:

- **External Secrets Operator** com GCP Secret Manager
- **Sealed Secrets** (Bitnami)
- **Workload Identity** (para credenciais GCP sem chave)

## Observações sobre o Worker

O worker cria pods de conector dinamicamente no namespace `airbyte`.
O `ServiceAccount airbyte-admin` possui um `Role` com permissão para
`create/delete/get/list pods` no namespace. Verifique que o cluster
não tem PodSecurityPolicy ou PSA (`enforce: restricted`) que bloqueie
esses pods — se tiver, adicione labels de exceção no namespace.
