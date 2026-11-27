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

### CI/CD (`.github/workflows/ci.yml`)

При кожному push у `main`:

1. `npm install`, `npm run build`, збереження артефакту;
2. генерація тегів образу з хешу коміту (`IMAGE_TAG`) і гілки (`BRANCH_TAG`);
3. авторизація в Docker Hub, збірка й пуш образу `<DOCKER_USERNAME>/nodeapp`;
4. підключення до EC2 по SSH: зупинка й видалення старого контейнера, `docker pull` і `docker run` нового образу;
5. перевірка, що застосунок відповідає на порту 3000.

Потрібні GitHub Secrets: `DOCKER_USERNAME`, `DOCKER_TOKEN`, `EC2_HOST`, `EC2_USER`, `EC2_SSH_KEY_B64`.
