# GitLab CI/CD — Настройка GitLab Runner на k3s сервере

## 📋 Обзор архитектуры

```
Push в GitLab main
        ↓
GitLab CI/CD Pipeline
        ↓
[build] → [push] → [deploy] → [migrate]
  ↓          ↓         ↓          ↓
Docker    Registry   Helm      Rails
build     image      upgrade   db:prepare
```

## 🔧 Варианты Runner'ов

### Вариант 1: GitLab.com Shared Runners (РЕКОМЕНДУЕТСЯ)

**Плюсы:**
- Не нужно настраивать свой runner
- Бесплатно 400 минут/месяц для private проектов
- Автоматическое масштабирование
- Не нагружает ваш сервер

**Минусы:**
- Ограниченные минуты
- Нет полного контроля над окружением

**Настройка:**
1. Откройте https://gitlab.com/youdo3/payakin-system/-/settings/ci_cd
2. Раздел **Runners** → убедитесь что **Shared runners** включены
3. Всё готово! `.gitlab-ci.yml` уже настроен для работы на shared runners

---

### Вариант 2: Свой Runner на сервере k3s

**Плюсы:**
- Неограниченное время
- Полный контроль
- Быстрее (нет overhead на загрузку образа)

**Минусы:**
- Нагружает ваш сервер
- Нужно поддерживать и обновлять
- Требует настройки

#### Шаг 1: Установка GitLab Runner на сервер

```bash
# SSH на сервер
ssh -i ~/.ssh/roadmate_deploy stepnoy_volk@mail.stepnoy-volk.ru

# Установка GitLab Runner
curl -L https://packages.gitlab.com/install/repositories/runner/gitlab-runner/script.deb.sh | sudo bash
sudo apt-get install gitlab-runner -y
```

#### Шаг 2: Регистрация Runner'а

1. Получите registration token:
   - Откройте https://gitlab.com/youdo3/payakin-system/-/settings/ci_cd
   - Раздел **Runners** → **New project runner**
   - Скопируйте токен (формата `glrt-xxxxx`)

2. Зарегистрируйте runner:

```bash
sudo gitlab-runner register \
  --non-interactive \
  --url "https://gitlab.com/" \
  --registration-token "ВАШ_ТОКЕН_ИЗ_GITLAB" \
  --executor "docker" \
  --docker-image "docker:27" \
  --docker-privileged \
  --docker-volumes "/certs/client" \
  --description "k3s-pasyakin-runner" \
  --tag-list "k3s,production" \
  --run-untagged="true" \
  --locked="false" \
  --access-level="not_protected"
```

#### Шаг 3: Настройка Docker-in-Docker

Runner требует Docker-in-Docker для сборки образов:

```bash
# Убедитесь что Docker установлен
docker --version

# Добавьте gitlab-runner в группу docker
sudo usermod -aG docker gitlab-runner

# Перезапустите runner
sudo gitlab-runner restart
```

#### Шаг 4: Проверка статуса

```bash
sudo gitlab-runner verify
sudo gitlab-runner status
```

---

### Вариант 3: Kubernetes Runner (для продвинутых)

Запускает runner прямо в k3s кластере как pod.

#### Шаг 1: Создайте namespace и секрет

```bash
kubectl create namespace gitlab-runner

# Создайте secret с registration token
kubectl create secret generic gitlab-runner-secret \
  --namespace gitlab-runner \
  --from-literal=runner-registration-token="ВАШ_ТОКЕН" \
  --from-literal=runner-token=""
```

#### Шаг 2: Установите GitLab Runner через Helm

```bash
# Добавьте репозиторий GitLab
helm repo add gitlab https://charts.gitlab.io
helm repo update

# Установите runner
helm install gitlab-runner gitlab/gitlab-runner \
  --namespace gitlab-runner \
  --set gitlabUrl=https://gitlab.com/ \
  --set runnerRegistrationToken="ВАШ_ТОКЕН" \
  --set rbac.create=true \
  --set rbac.resources.namespaces="pasyakin-system" \
  --set runners.privileged=true \
  --set runners.tags="k3s,production"
```

#### Шаг 3: Проверьте что runner зарегистрировался

```bash
kubectl get pods -n gitlab-runner
kubectl logs -n gitlab-runner -l app=gitlab-runner -f
```

---

## 🔐 Настройка CI/CD Variables в GitLab

### Шаг 1: Откройте настройки

https://gitlab.com/youdo3/payakin-system/-/settings/ci_cd

### Шаг 2: Добавьте переменные

Раздел **Variables** → **Add variable**

| Variable | Type | Value | Protected | Masked |
|----------|------|-------|-----------|--------|
| `REGISTRY_USERNAME` | variable | Ваш логин в youdo.cr.cloud.ru | ❌ | ❌ |
| `REGISTRY_PASSWORD` | variable | Ваш пароль от registry | ❌ | ✅ |
| `RAILS_MASTER_KEY` | variable | Ключ из config/master.key | ❌ | ✅ |
| `SECRET_KEY_BASE` | variable | Сгенерированный секрет | ❌ | ✅ |
| `KUBE_CONFIG` | variable | Base64 encoded kubeconfig | ❌ | ✅ |
| `POSTGRES_PASSWORD` | variable | Пароль PostgreSQL | ❌ | ✅ |
| `REDIS_PASSWORD` | variable | Пароль Redis | ❌ | ✅ |

### Как получить значения:

#### REGISTRY_USERNAME / REGISTRY_PASSWORD
Логин и пароль от `youdo.cr.cloud.ru` (указаны в вашем `.env`)

#### RAILS_MASTER_KEY
```bash
cat pasyakin_system/config/master.key
```

#### SECRET_KEY_BASE
```bash
cd pasyakin_system && bin/rails secret
```

#### KUBE_CONFIG (Base64 encoded)
```bash
# На вашем Mac
base64 -i ~/.kube/config | pbcopy
# Вставьте результат в GitLab
```

#### POSTGRES_PASSWORD / REDIS_PASSWORD
Пароли из вашего `pasyakin_system/.env` или `values.yaml`

---

## 🚀 Запуск пайплайна

После настройки:

1. Запушите изменения:
```bash
cd /Users/sv/youdo/pasyakin
git add pasyakin_system
git commit -m "Добавлен GitLab CI/CD пайплайн"
git push gitlab main
```

2. Откройте https://gitlab.com/youdo3/payakin-system/-/pipelines

3. Пайплайн запустится автоматически!

---

## 📊 Структура пайплайна

### Stage 1: build
- Собирает Docker образ с `--platform linux/amd64`
- Сохраняет образ как artifact
- Генерирует тег: `2026-04-08-{CI_PIPELINE_ID}`

### Stage 2: push
- Загружает образ в `youdo.cr.cloud.ru/pasyakin-system`
- Пушит с тегом версии и `latest`

### Stage 3: deploy
- Подключается к k3s кластеру через `KUBE_CONFIG`
- Выполняет `helm upgrade --install`
- Ждёт завершения rollout (до 5 минут)

### Stage 4: migrate
- Создаёт Kubernetes Job для `rails db:prepare`
- Ждёт завершения миграции
- Автоматически удаляет job после успеха

---

## ⚙️ Кастомизация

### Изменить теги образов

В `.gitlab-ci.yml` найдите:
```yaml
.image_tag: &image_tag |
  export IMAGE_TAG="$(date +%Y-%m-%d)-${CI_PIPELINE_ID}"
```

Примеры форматов:
- `$(date +%Y.%m.%d)-${CI_PIPELINE_ID}` → `2026.04.08-123`
- `$(date +%Y%m%d)-${CI_COMMIT_SHORT_SHA}` → `20260408-a1b2c3d`
- `${CI_COMMIT_TAG:-$(date +%Y%m%d%H%M%S)}` → `20260408123456`

### Пропустить пайплайн для определённых файлов

Добавьте в `.gitlab-ci.yml`:
```yaml
workflow:
  rules:
    - if: '$CI_COMMIT_MESSAGE =~ /skip ci/'
      when: never
    - if: '$CI_PIPELINE_SOURCE == "push"'
```

### Добавить уведомления

```yaml
# В конец .gitlab-ci.yml
notify:
  stage: deploy
  script:
    - echo "Деплой завершён!" | curl -X POST -d @- https://your-webhook-url
  when: on_success
```

---

## 🐛 Troubleshooting

### Ошибка: "docker: command not found"
Runner не имеет Docker. Убедитесь что:
- Используете `docker:27` образ с `docker:27-dind` сервисом
- Runner зарегистрирован с `--executor "docker"`

### Ошибка: "unauthorized: authentication required"
Неверные credentials для registry. Проверьте:
- `REGISTRY_USERNAME` и `REGISTRY_PASSWORD` в GitLab Variables
- Что пользователь имеет доступ к `youdo.cr.cloud.ru`

### Ошибка: "kubectl: command not found"
В deploy stage используется `alpine/helm:3.14` который включает kubectl.
Если ошибка остаётся, добавьте в `before_script`:
```yaml
- apk add --no-cache kubectl
```

### Ошибка: "Unauthorized" при подключении к k3s
`KUBE_CONFIG` неверно закодирован. Перекодируйте:
```bash
base64 -i ~/.kube/config | pbcopy
```

### Пайплайн не запускается
1. Проверьте что `.gitlab-ci.yml` в корне репозитория (`pasyakin_system/.gitlab-ci.yml`)
2. В настройках CI/CD убедитесь что CI/CD enabled
3. Проверьте что push был в ветку `main`

### Helm deploy завис
```bash
# Проверьте статус вручную
kubectl get pods -n pasyakin-system
kubectl describe deployment pasyakin-system -n pasyakin-system
kubectl logs -n pasyakin-system -l app.kubernetes.io/name=pasyakin-system -f
```

---

## 📝 Рекомендуемый подход

**Для вашего случая рекомендую:**

1. **Использовать GitLab.com Shared Runners** для build/push
   - Бесплатно, не нагружает сервер
   - Автоматическое масштабирование

2. **Для deploy использовать свой runner на сервере**
   - Имеет прямой доступ к k3s
   - Быстрее, нет проблем с kubeconfig

3. **Или полностью shared runners**
   - Просто настройте `KUBE_CONFIG` variable
   - Всё будет работать из коробки

**Минимальная настройка для старта:**
1. Добавьте CI/CD Variables в GitLab
2. Убедитесь что Shared Runners включены
3. Push в main → пайплайн запустится автоматически!
