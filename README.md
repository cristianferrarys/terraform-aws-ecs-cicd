# Terraform AWS ECS CI/CD

Infraestructura como código para desplegar una aplicación en contenedores sobre **AWS ECS Fargate**, con un pipeline de CI/CD que construye la imagen y la despliega automáticamente con cada push a GitHub.

Cada **workspace de Terraform** representa un entorno aislado (`dev`, `prod`, etc.) con su propio repositorio ECR, cluster, balanceador y pipeline.

## Arquitectura

```mermaid
flowchart LR
    dev([Developer]) -- git push --> gh[GitHub repo]

    subgraph pipeline[AWS CodePipeline]
        direction LR
        src[Source<br/>CodeConnections] --> build[Build<br/>CodeBuild] --> deploy[Deploy<br/>ECS]
    end

    gh --> src
    build -- docker push --> ecr[(Amazon ECR)]
    deploy -- update service --> svc

    subgraph vpc[Default VPC · 3 AZ]
        alb[Application<br/>Load Balancer] --> svc[ECS Service<br/>Fargate tasks]
    end

    ecr -. pull image .-> svc
    user([Usuario]) -- HTTP :80 --> alb
```

1. Un push a la rama configurada dispara el pipeline mediante una conexión de **AWS CodeConnections** (ex CodeStar Connections).
2. **CodeBuild** construye la imagen Docker, la publica en **ECR** y genera `imagedefinitions.json`.
3. La etapa **Deploy** actualiza el servicio de **ECS Fargate** con la nueva imagen.
4. Un **Application Load Balancer** público expone la aplicación en el puerto 80. Solo el ALB puede alcanzar las tareas.

## Estructura

```text
.
├── bootstrap/              # Bucket S3 + tabla DynamoDB para el state remoto (se ejecuta una vez)
├── modules/
│   ├── ecr/                # Repositorio de imágenes
│   ├── codebuild/          # Proyecto de build + rol IAM
│   ├── codepipeline/       # Pipeline Source → Build → Deploy + bucket de artefactos
│   ├── ecs/                # Cluster, task definition, servicio, ALB y security groups
│   └── tf-state/           # Recursos del backend remoto (usado por bootstrap/)
├── backend.tf              # Backend S3 (configuración parcial)
├── main.tf                 # Composición de módulos
├── locals.tf               # Convención de nombres por workspace
├── variables.tf
├── outputs.tf
├── providers.tf
├── versions.tf
├── backend.hcl.example
└── terraform.tfvars.example
```

## Requisitos

- [Terraform](https://developer.hashicorp.com/terraform/install) >= 1.5.7
- [AWS CLI](https://docs.aws.amazon.com/cli/latest/userguide/getting-started-install.html) con credenciales configuradas
- Una **conexión de AWS CodeConnections a GitHub** ya creada y autorizada (consola de AWS → *Developer Tools* → *Settings* → *Connections*). Terraform solo recibe su ARN.
- La aplicación debe tener un `Dockerfile` y un `buildspec.yml` en la raíz (ver [ejemplo](#buildspec-de-la-aplicación)).

## Uso

### 1. Crear el backend remoto (una sola vez)

```bash
cd bootstrap
terraform init
terraform apply -var="bucket_name=<nombre-unico-del-bucket>"
cd ..
```

### 2. Configurar valores

```bash
cp backend.hcl.example backend.hcl                 # completar con los outputs de bootstrap
cp terraform.tfvars.example terraform.tfvars       # completar ARN de la conexión y repos
```

Ninguno de los dos archivos se versiona: están en `.gitignore`.

### 3. Desplegar un entorno

```bash
terraform init -backend-config=backend.hcl
terraform workspace new dev        # o: terraform workspace select dev
terraform plan
terraform apply
```

El nombre del workspace tiene que existir como clave en `environments` dentro de `terraform.tfvars`.

### Outputs

| Output               | Descripción                                    |
| -------------------- | ---------------------------------------------- |
| `ecr_repository_url` | URL del repositorio ECR                        |
| `app_url`            | URL pública de la aplicación a través del ALB |
| `pipeline_name`      | Nombre del pipeline del entorno                |

## Variables

| Variable                  | Tipo          | Default     | Descripción                                               |
| ------------------------- | ------------- | ----------- | --------------------------------------------------------- |
| `region`                  | `string`      | `us-west-2` | Región de AWS                                             |
| `aws_profile`             | `string`      | `null`      | Perfil de AWS CLI (`null` usa las variables de entorno)   |
| `codestar_connection_arn` | `string`      | —           | ARN de la conexión a GitHub                               |
| `environments`            | `map(object)` | —           | Configuración por workspace (ver abajo)                   |

Campos de cada entrada de `environments`:

| Campo            | Default | Descripción                                  |
| ---------------- | ------- | -------------------------------------------- |
| `github_repo`    | —       | Repositorio de la app en formato `owner/name` |
| `branch`         | `main`  | Rama que dispara el pipeline                 |
| `container_port` | `8000`  | Puerto que expone el contenedor              |
| `desired_count`  | `1`     | Cantidad de tareas en ejecución              |

### Convención de nombres

Todos los recursos llevan como prefijo el nombre del workspace. Por ejemplo, en `dev`:

| Recurso         | Nombre             |
| --------------- | ------------------ |
| ECR             | `dev`              |
| CodeBuild       | `dev-cb`           |
| Cluster ECS     | `dev-cluster`      |
| Servicio ECS    | `dev-service`      |
| Contenedor      | `dev-task`         |
| ALB             | `dev-alb`          |
| Pipeline        | `dev-pipeline`     |

## Buildspec de la aplicación

La etapa Deploy espera un `imagedefinitions.json` cuyo `name` coincida con el contenedor de la task definition (`<workspace>-task`). Ejemplo para el workspace `dev`:

```yaml
version: 0.2

env:
  variables:
    CONTAINER_NAME: dev-task

phases:
  pre_build:
    commands:
      - aws ecr get-login-password --region $AWS_DEFAULT_REGION | docker login --username AWS --password-stdin ${REPOSITORY_URI%%/*}
      - IMAGE_TAG=$(echo $CODEBUILD_RESOLVED_SOURCE_VERSION | cut -c 1-7)
  build:
    commands:
      - docker build -t $REPOSITORY_URI:latest -t $REPOSITORY_URI:$IMAGE_TAG .
  post_build:
    commands:
      - docker push --all-tags $REPOSITORY_URI
      - printf '[{"name":"%s","imageUri":"%s"}]' $CONTAINER_NAME $REPOSITORY_URI:$IMAGE_TAG > imagedefinitions.json

artifacts:
  files:
    - imagedefinitions.json
```

`REPOSITORY_URI` lo inyecta CodeBuild automáticamente.

## Pruebas locales con Floci

[Floci](https://github.com/floci-io/floci) es un emulador de AWS gratuito y de código abierto que corre en Docker. Sirve para validar que la infraestructura se aplica sin una cuenta de AWS y sin costo.

```bash
make local-up       # levanta Floci en localhost:4566
make local-apply    # terraform apply contra el emulador (workspace "sandbox")
make local-push     # construye local/sample-app, la sube al ECR y redespliega el servicio
make local-check    # muestra desired/running del servicio y le hace un curl a la task
make local-down     # detiene Floci y borra el estado, los contenedores y las imágenes
make local-test     # ciclo completo: up + apply + down
```

Después de `make local-push`, ECS levanta la task como un contenedor Docker real (`floci-aws-ecs-*-sandbox-task`) que responde en el puerto 8000.

Cómo funciona:

- `local/tf.sh` copia `local/floci_override.tf.tpl` como `floci_override.tf` en la raíz durante la ejecución y lo borra al terminar. Ese override reemplaza el backend S3 por uno local en `local/.state/` y apunta el provider a Floci.
- Usa un `TF_DATA_DIR` propio (`local/.terraform`), así que no interfiere con el `init` del backend real.
- Los valores falsos están en `local/floci.tfvars`.

Limitaciones:

- ECS, ECR y CodeBuild corren con Docker real. El ALB y CodePipeline son simulados.
- CodeStar Connections no está emulado, así que el pipeline se crea pero el paso Source no se ejecuta.
- `terraform destroy` falla al borrar el proyecto de CodeBuild por un bug de Floci. Usá `make local-down`: el estado vive en memoria.
- El workspace se llama `sandbox` y no `local` porque el ECR de Floci falla al subir el tag `latest` a un repositorio llamado `local`.
- El primer `docker push` puede fallar mientras Floci arranca el registry; `make local-push` reintenta solo.
- Montar `/var/run/docker.sock` equivale a dar acceso root al host. Usalo solo en tu máquina.

## Comandos útiles

```bash
terraform fmt -recursive      # formatear el código
terraform validate            # validar sintaxis y referencias
terraform workspace list      # ver entornos
terraform state list          # ver recursos gestionados
terraform destroy             # eliminar el entorno del workspace actual
```

## Limitaciones conocidas

- Usa la **VPC default** con subnets públicas y IP pública en las tareas. Para producción conviene una VPC dedicada con subnets privadas y NAT.
- Solo HTTP (puerto 80). Para HTTPS hace falta agregar un certificado de ACM y un listener en el 443.
- Las políticas IAM usan `Resource = "*"` en varias acciones. Se pueden acotar a los ARN concretos.
- El servicio ignora cambios en `task_definition`, porque el pipeline registra revisiones nuevas en cada deploy.
