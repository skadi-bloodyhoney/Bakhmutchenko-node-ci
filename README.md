## CI-node-demo

Простий Node.js-застосунок (HTTP-сервер на порту 3000) з CI/CD у GitHub Actions.

### Docker

- `Dockerfile` — образ на базі офіційного `node:lts`: спочатку копіюються `package*.json` і встановлюються залежності (`npm install`), потім решта проєкту; порт `3000` (`EXPOSE`), запуск через `CMD`.
- `.dockerignore` — виключає з образу `node_modules`, `.env`, `.git` та інші зайві файли.

Локальна збірка з тегом за хешем останнього коміту:

```bash
docker build -t <your-name>/nodeapp:$(git rev-parse --short HEAD) .
docker run -d --name nodeapp -p 3000:3000 <your-name>/nodeapp:$(git rev-parse --short HEAD)
```

### Docker Compose (Node.js + PostgreSQL)

`docker-compose.yml` описує два сервіси:

- `app` — застосунок, збирається з `Dockerfile` (`build: .`); образ `skadibloody/nodeapp:${IMAGE_TAG}`; порт `3000:3000`; стартує після того, як `db` готовий (`depends_on` + healthcheck);
- `db` — `postgres:15` з базою `mydb`; дані зберігаються в томі `pgdata`.

`index.js` підключається до бази за іменем сервісу `db` (бібліотека `pg`) і пише в лог `Connected to Postgres!`.

```bash
docker compose up -d
docker compose logs
curl http://localhost:3000
```

### Terraform (`terraform/`)

Інфраструктура AWS описана як код:

- `main.tf` — провайдер `aws`, Security Group (порти 22 і 3000) та інстанс EC2 (`user_data` встановлює Docker і Docker Compose);
- `variables.tf` — змінні: регіон, AMI, тип інстансу, назва ключа, шлях до ключа;
- `outputs.tf` — `instance_ip` (публічна IP-адреса EC2), `instance_id`, `ssh_command`;
- `terraform.tfvars` — значення змінних (регіон `eu-north-1`, Ubuntu 24.04, `t3.micro`, ключ `devops-key`).

```bash
cd terraform
terraform init
terraform plan
terraform apply    # підтвердити "yes"; у виводі — instance_ip
terraform destroy  # після перевірки — видалити ресурси
```

Отриманий `instance_ip` записується в GitHub Secret `EC2_HOST`, і пайплайн деплоїть застосунок на цей сервер.

### CI/CD (`.github/workflows/ci.yml`)

При кожному push у `main`:

1. `npm install`, `npm run build`, збереження артефакту;
2. генерація тегів образу з хешу коміту (`IMAGE_TAG`) і гілки (`BRANCH_TAG`);
3. авторизація в Docker Hub, збірка й пуш образу `<DOCKER_USERNAME>/nodeapp`;
4. підключення до EC2 по SSH: копіювання `docker-compose.yml`, `docker pull` нового образу, `docker compose down` і `IMAGE_TAG=<хеш> docker compose up -d`;
5. перевірка, що застосунок відповідає на порту 3000.

Потрібні GitHub Secrets: `DOCKER_USERNAME`, `DOCKER_TOKEN`, `EC2_HOST`, `EC2_USER`, `EC2_SSH_KEY_B64`.
