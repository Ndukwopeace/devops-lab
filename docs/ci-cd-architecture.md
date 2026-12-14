# DevOps Lab — CI/CD Architecture

## 1. Project objective

Implement an automated CI/CD pipeline that validates, tests, builds and publishes a microservices application.

## 2. Technologies

| Component | Technology | Host port | Database |
|---|---|---:|---|
| Frontend | Nuxt | 3000 | None |
| Python API | FastAPI | 8080 | PostgreSQL |
| Node API | Express.js | 4000 | PostgreSQL |
| Java API | Spring Boot | 8083 | MySQL |
| Database | PostgreSQL | Internal | — |
| Database | MySQL | Internal | — |

## 3. Application architecture

```mermaid
flowchart TD
    Python[Python API] --> PostgreSQL
    Node[Node.js API] --> PostgreSQL
    Java[Java API] --> MySQL
    Frontend[Nuxt Frontend]
```

Docker Compose manages the application containers, internal networking, database volumes and startup dependencies.

## 4. CI/CD architecture

```mermaid
flowchart TD
    A[Git Push] --> B[Validate]
    B --> C[Frontend Tests]
    B --> D[Python Tests]
    B --> E[Node Tests]
    B --> F[Java Tests]
    B --> G[Integration Tests]
    C --> H[Package]
    D --> H
    E --> H
    F --> H
    G --> H
    H --> I[Publish to GHCR on main]
```

All required tests must succeed before release images are built and published.

## 5. Standard commands

| Command | Purpose |
|---|---|
| make validate | Validate configuration |
| make test | Run component tests |
| make integration | Run database integration tests |
| make build | Build Docker images |
| make up | Start the application |
| make down | Stop the application |
| make logs | Display application logs |
| make status | Display container status |

## 6. Application endpoints

| Component | Endpoint | Purpose |
|---|---|---|
| Frontend | / | Application homepage |
| Python API | /health | Application health |
| Python API | /ready | Database readiness |
| Node API | /health | Application health |
| Node API | /ready | Database readiness |
| Java API | /health | Application health |
| Java API | /ready | Database readiness |

## 7. Container registry

GitHub Container Registry stores the four application images.

Image naming convention:

- ghcr.io/ndukwopeace/devops-lab/frontend:COMMIT_SHA
- ghcr.io/ndukwopeace/devops-lab/python-api:COMMIT_SHA
- ghcr.io/ndukwopeace/devops-lab/node-api:COMMIT_SHA
- ghcr.io/ndukwopeace/devops-lab/java-api:COMMIT_SHA

Commit-based tags provide traceability between images and source code.

## 8. Environment variables

| Variable | Purpose |
|---|---|
| DB_HOST | Database hostname |
| DB_PORT | Database port |
| DB_NAME | Database name |
| DB_USER | Database username |
| DB_PASSWORD | Database password |
| MYSQL_ROOT_PASSWORD | MySQL administrator password |

Local credentials are stored in an ignored .env file. Temporary test credentials are used in CI.

## 9. Pipeline optimization

- Parallel component testing.
- Independent Docker image builds.
- Docker BuildKit layer caching.
- Dependency lockfiles.
- Multi-stage builds where appropriate.

## 10. Implementation decisions

GitHub Actions is used instead of self-hosted GitLab CI/CD to reduce infrastructure overhead.

Database integration tests use isolated, disposable databases.

Image publication is restricted to the main branch.

## 11. Current limitations

- Frontend-to-API connectivity remains to be implemented.
- Production security controls will be introduced in subsequent CLOs.
- Pipeline performance and failure-propagation evidence must be recorded after verification.
