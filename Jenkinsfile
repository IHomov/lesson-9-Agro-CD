pipeline {
  agent {
    kubernetes {
      yaml '''
apiVersion: v1
kind: Pod
spec:
  serviceAccountName: jenkins
  containers:
    - name: kaniko
      image: gcr.io/kaniko-project/executor:debug
      command:
        - /busybox/cat
      tty: true
    - name: git
      image: alpine/git:latest
      command:
        - /bin/cat
      tty: true
'''
    }
  }

  environment {
    AWS_REGION      = 'us-west-2'
    ECR_REGISTRY    = '578417824941.dkr.ecr.us-west-2.amazonaws.com'
    ECR_REPOSITORY  = 'django-app'
    GIT_REPO_URL    = 'https://github.com/IHomov/lesson-9-Agro-CD.git'
    GIT_BRANCH      = 'lesson-8-9'
    VALUES_FILE     = 'charts/django-app/values.yaml'
    GITHUB_CREDS_ID = 'github-pat'
  }

  stages {
    stage('Checkout & Tag') {
      steps {
        container('git') {
          sh '''
            set -e
            SHORT_SHA=$(git rev-parse --short HEAD)
            echo "build-${BUILD_NUMBER}-${SHORT_SHA}" > image_tag.txt
            echo "Generated image tag: $(cat image_tag.txt)"
          '''
        }
      }
    }

    stage('Build & Push to ECR') {
      steps {
        container('kaniko') {
          sh '''
            set -e
            IMAGE_TAG=$(cat image_tag.txt)
            /kaniko/executor \
              --context=. \
              --dockerfile=Dockerfile \
              --destination=${ECR_REGISTRY}/${ECR_REPOSITORY}:${IMAGE_TAG}
          '''
        }
      }
    }

    stage('Update Helm Values & Push') {
      steps {
        container('git') {
          withCredentials([string(credentialsId: "${GITHUB_CREDS_ID}", variable: 'GIT_TOKEN')]) {
            sh '''
              set -e
              IMAGE_TAG=$(cat image_tag.txt)
              CLEAN_REPO_URL=${GIT_REPO_URL#https://}

              git config user.name "Jenkins CI"
              git config user.email "jenkins-ci@example.com"

              sed -i "s/tag:.*/tag: \\"${IMAGE_TAG}\\"/" "${VALUES_FILE}"
              git add "${VALUES_FILE}"
              git commit -m "ci: update django-app image tag to ${IMAGE_TAG}"
              git push "https://${GIT_TOKEN}@${CLEAN_REPO_URL}" "HEAD:${GIT_BRANCH}"
            '''
          }
        }
      }
    }
  }

  post {
    always {
      cleanWs()
    }
  }
}