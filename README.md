# End-to-End GitOps CI/CD Pipeline: Jenkins, Kaniko, Amazon ECR, Helm & Argo CD

Автоматизований цикл збірки, доставки та GitOps-розгортання Django-застосунку (`django-app`) в Amazon EKS із використанням Jenkins (pod-агенти на базі Kubernetes), Kaniko, Amazon ECR, Helm та Argo CD[cite: 5, 6, 9].

## Архітектура та стек

* **CI / Збірка образу:** Jenkins із Kubernetes pod-агентом (контейнери `kaniko`, `git`, `jnlp`) та Kaniko для збірки Docker-образу без Docker-in-Docker
* **Реєстр контейнерів:** Amazon ECR (`578417824941.dkr.ecr.us-west-2.amazonaws.com/django-app`)[cite: 6]
* **GitOps та CD:** GitHub репозиторій (`IHomov/lesson-9-Agro-CD`, гілка `lesson-8-9`), Helm chart у `charts/django-app` та Argo CD
* **Інфраструктура та кластер:** Terraform (`backend.tf`, `main.tf`, `outputs.tf`, `modules/`) та Amazon EKS (`us-west-2`, namespace `default`)
* **Застосунок:** Django-сервіс із health-ендпоінтами `/health/` та `/healthz/`, що повертають JSON `{"status": "ok", "service": "django-app"}`[cite: 3]

## Що було реалізовано та налаштовано

1. **Налаштування Jenkins та доступів до GitHub**
   * Підготовлено декларативний пайплайн з pod-агентом (`kaniko`, `git`, `jnlp`).
   * Налаштовано credentials `github-pat` з типом **Username with password**, **Scope: Global** та правами на запис у GitOps-репозиторій для автоматичного оновлення маніфестів.

2. **Збірка та публікація образу (Build #10)**
   * Під час виконання пайплайну `#10` Kaniko зібрав образ та запушив його в Amazon ECR під тегом `build-10-8fd8bb3` (`578417824941.dkr.ecr.us-west-2.amazonaws.com/django-app:build-10-8fd8bb3`).

3. **Оновлення GitOps-маніфестів та синхронізація в Argo CD**
   * Пайплайн автоматично оновив `image.tag` на `"build-10-8fd8bb3"` у файлі `charts/django-app/values.yaml` у гілці `lesson-8-9` та створив коміт від `Jenkins CI` (`b4ecd30`: `chore: update django-app image tag to build-10-8fd8bb3`)[cite: 5, 6].
   * Argo CD підхопив зміни з Git та синхронізував стан застосунку в кластері (`Synced` / `Healthy`).

4. **Перевірка роботи застосунку в EKS**
   * Перевірено стан поду `django-app-6849bddff7-vkjcm` у namespace `default` (`1/1 Running`) та сервісу `django-app` (`ClusterIP`, порт `80` -> `8000`)[cite: 1, 6].
   * Через `kubectl port-forward svc/django-app -n default 8080:80` перевірено ендпоінт `/healthz/` — отримано відповідь `200 OK` з тілом `{"status": "ok", "service": "django-app"}` (кореневий шлях `/` повертає `404 Not Found`, оскільки в `urls.py` визначені лише `/health/` та `/healthz/`)[cite: 1, 2, 3].

## Очищення хмарних ресурсів

Після перевірки роботи пайплайну та кластера інфраструктура видаляється через Terraform (`terraform plan -destroy` та `terraform destroy`) з обов'язковою перевіркою активних ресурсів у консолі AWS (зокрема EC2 / EKS / ECR / NAT / балансувальників), щоб уникнути зайвих витрат[cite: 7, 8, 9].