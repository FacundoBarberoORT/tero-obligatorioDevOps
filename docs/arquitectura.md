# Arquitectura

## Arquitectura general (por ambiente)

```mermaid
flowchart LR
  U[Usuario] -->|"HTTP 80"| ALB[Balanceador]
  A[Administrador] -->|"HTTP 8081"| ALB
  subgraph ECS["ECS Fargate: una tarea por ambiente"]
    UI["ui 8080"]
    ADM["admin 8081"]
    CAT["catalog 8082"]
    ORD["orders 8083"]
    CART["cart 8084"]
    CHK["checkout 8085"]
    DB[("postgres 5432")]
    RED[("redis 6379")]
  end
  ALB --> UI
  ALB --> ADM
  UI --> CAT
  UI --> CART
  UI --> CHK
  UI --> ORD
  CHK --> ORD
  CHK --> RED
  CAT --> DB
  ORD --> DB
  CART --> DB
  ADM --> DB
  ECR[("ECR del ambiente")] -.->|"imágenes"| ECS
  SM["Secrets Manager"] -.->|"credenciales"| ECS
  ECS -.->|"logs"| CW["CloudWatch Logs"]
  CW --> MET["Métricas y alarmas"]
  MET --> SNS["SNS"]
  SNS --> LAM["Lambda registrar-incidente"]
```

Los contenedores de la tarea se hablan por `localhost`, cada uno en su puerto. La base y Redis no están expuestos: el grupo de seguridad solo acepta tráfico del balanceador.

## Pipeline CI/CD con los controles de seguridad

```mermaid
flowchart LR
  PR["Pull request"] --> B["Build de 6 imágenes"]
  B --> T["Pruebas de integración (Newman)"]
  PR --> G["Gitleaks: secretos"]
  PR --> S["Semgrep: SAST"]
  PR --> D["Trivy: dependencias"]
  PR --> I["Trivy: imágenes"]
  T --> M{"¿Todo en verde?"}
  G --> M
  S --> M
  D --> M
  I --> M
  M -->|"sí, con 1 aprobación"| MAIN["Merge a main"]
  MAIN --> R["Release manual"]
  R --> DEV["Dev: publicar, apply, pruebas"]
  DEV -->|"pasa"| TEST["Test: publicar, apply, pruebas"]
  TEST -->|"pasa y con aprobación"| PROD["Prod: publicar, apply, pruebas"]
```

Publicar es: construir, escanear con Trivy y recién entonces subir a ECR. Cada ambiente solo se despliega si el anterior pasó sus pruebas.

## Estrategia de ramas (GitHub Flow)

```mermaid
gitGraph
  commit id: "inicio"
  branch feature
  commit id: "cambio"
  commit id: "ajuste tras la revisión"
  checkout main
  merge feature tag: "PR aprobado con checks en verde"
  branch fix
  commit id: "corrección"
  checkout main
  merge fix tag: "PR aprobado"
```

`main` está protegida: solo se entra por pull request, con una aprobación de otra cuenta, conversaciones resueltas, checks obligatorios y sin excepciones para administradores.
