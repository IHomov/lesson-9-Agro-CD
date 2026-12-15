# Django App — CI/CD з Jenkins, ECR та GitOps через Argo CD (AWS EKS)
Проєкт демонструє повний цикл доставки Django-застосунку в кластер Amazon EKS (us-west-2): збірку контейнера у pod-агенті Jenkins (Kaniko), збереження образу в Amazon ECR, автоматичне оновлення тегу в Helm-чарті в Git-репозиторії та синхронізацію стану кластера через Argo CD.

## Архітектура та компоненти
Інфраструктура (Terraform): VPC/мережа, кластер EKS (us-west-2), worker-ноди, репозиторій ECR (django-app) та модуль розгортання Jenkins (modules/jenkins).


* **CI (Jenkins):** запуск збірок у Kubernetes pod-агентах (kaniko, git, jnlp), збірка та пуш Docker-образу в ECR (578417824941.dkr.ecr.us-west-2.amazonaws.com/django-app), коміт нового image.tag у charts/django-app/values.yaml у гілці lesson-8-9 через github-pat.

* **GitOps & CD (Argo CD + Helm):** відстеження репозиторію IHomov/lesson-9-Agro-CD (гілка lesson-8-9, шлях charts/django-app) та автоматичне/ручне розгортання застосунку django-app у кластері.

* **Застосунок:** Django-сервіс із health-ендпоінтом /healthz/, який повертає {"status": "ok", "service": "django-app"}.

## Як застосувати Terraform
* Перейди до кореневої директорії проєкту та перевір файли конфігурації (backend.tf, main.tf, outputs.tf, modules/).

* Ініціалізуй Terraform (за потреби з переналаштуванням або міграцією бекенда):

* виконай terraform init або terraform init -reconfigure (якщо змінювався backend).

* Перевір план і розгорни інфраструктуру в регіоні us-west-2 через terraform plan та terraform apply.

* Онови kubeconfig для роботи з кластером EKS через kubectl:

* aws eks update-kubeconfig --region us-west-2 --name <назва_екс_кластера>

## Як перевірити Jenkins job
* Відкрий веб-інтерфейс Jenkins (розгорнутий у кластері через modules/jenkins) і перейди до job'и збірки та доставки django-app.

* Запусти збірку вручну (Build Now) або через зміну в репозиторії та простеж виконання етапів у pod-агенті:

* збірка образу Django через Kaniko;

* пуш образу в Amazon ECR (578417824941.dkr.ecr.us-west-2.amazonaws.com/django-app, наприклад тег build-10-8fd8bb3);

* оновлення поля image.tag у charts/django-app/values.yaml у гілці lesson-8-9 репозиторію IHomov/lesson-9-Agro-CD від імені Jenkins CI з використанням github-pat.

* Переконайся, що збірка завершилась зі статусом Success і в консольному лозі немає помилок авторизації, пушу в ECR чи пушу в GitHub.

## Як побачити результат в Argo CD
* Відкрий інтерфейс Argo CD та знайди застосунок django-app (налаштований на репозиторій IHomov/lesson-9-Agro-CD, гілку lesson-8-9 та директорію charts/django-app).

* Переконайся, що Argo CD підхопив свіжий коміт із новим тегом образа (build-10-8fd8bb3), а статуси застосунку — Synced та Healthy.

* Перевір поди, сервіс і health-ендпоінт застосунку у кластері командами kubectl get pods -n default, kubectl get svc django-app -n default та kubectl port-forward svc/django-app -n default 8080:80.

* Відкрий у браузері або запитай через curl / Invoke-RestMethod адресу http://localhost:8080/healthz/ — у відповідь має повернутися статус 200 OK та JSON {"status": "ok", "service": "django-app"}.

## Очищення ресурсів (Teardown)
Щоб уникнути зайвих витрат в AWS після завершення роботи:

* Видали ресурси Terraform (terraform destroy), а за потреби вручну очисти та видали бакет стейту S3, таблицю DynamoDB та образи/репозиторій ECR (django-app).

* Перевір у консолі AWS (us-west-2 та інші регіони), що не залишилось активних EC2-інстансів, Load Balancer, NAT Gateway, томів EBS чи кластерів EKS.

## Схема CI/CD

```mermaid
flowchart LR
    Git[GitHub Repo<br/>IHomov/lesson-9-Agro-CD] -->|Webhook / Build Now| Jenkins[Jenkins Pod<br/>kaniko + git]
    Jenkins -->|Push image: build-N-sha| ECR[Amazon ECR<br/>django-app]
    Jenkins -->|Commit new image.tag<br/>values.yaml| Git
    ArgoCD[Argo CD<br/>GitOps Sync] -->|Watch branch lesson-8-9<br/>charts/django-app| Git
    ArgoCD -->|Deploy & Self-Heal| EKS[Amazon EKS<br/>django-app pod]



