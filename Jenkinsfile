pipeline {
    agent any

    options {
        skipDefaultCheckout(true)
        disableConcurrentBuilds()
        timeout(time: 30, unit: 'MINUTES')
    }

    environment {
        COMPOSE_FILE = 'compose.yaml:compose.jenkins.yaml'
        COMPOSE_PROJECT_NAME = 'ea2-jenkins-lab'
    }

    stages {
        stage('Checkout') {
            steps {
                checkout scm

                script {
                    env.SHARED_WORKSPACE = env.WORKSPACE.replace(
                        '/var/jenkins_home',
                        '/workspace'
                    )

                    env.JENKINS_TF_WORKDIR =
                        "${env.SHARED_WORKSPACE}/terraform"
                }

                sh 'git rev-parse HEAD'
                sh 'docker version'
                sh 'docker compose version'
            }
        }

        stage('Pruebas unitarias') {
            steps {
                sh '''
                    docker run --rm \
                        --user "$(id -u):$(id -g)" \
                        -v sise-jenkins-home:/workspace \
                        -w "$SHARED_WORKSPACE" \
                        python:3.12-slim \
                        python -m unittest discover -s tests -v
                '''
            }
        }

        stage('Paquete Lambda') {
            steps {
                sh '''
                    docker run --rm \
                        --user "$(id -u):$(id -g)" \
                        -v sise-jenkins-home:/workspace \
                        -w "$SHARED_WORKSPACE" \
                        python:3.12-slim \
                        python scripts/package_lambda.py

                    sha256sum dist/lambda.zip
                '''
            }
        }

        stage('Iniciar FLOCI') {
            steps {
                sh 'docker compose up -d --wait floci'
                sh 'docker compose ps'
            }
        }

        stage('Terraform Init y Validate') {
            steps {
                sh 'docker compose run --rm terraform init -input=false'
                sh 'docker compose run --rm terraform fmt -check'
                sh 'docker compose run --rm terraform validate'
            }
        }

        stage('Terraform Plan') {
            steps {
                sh '''
                    docker compose run --rm \
                        -e AWS_ACCESS_KEY_ID=test \
                        -e AWS_SECRET_ACCESS_KEY=test \
                        terraform plan -input=false -out=ea2.tfplan
                '''
            }
        }

        stage('Terraform Apply') {
            steps {
                sh '''
                    docker compose run --rm \
                        -e AWS_ACCESS_KEY_ID=test \
                        -e AWS_SECRET_ACCESS_KEY=test \
                        terraform apply -input=false ea2.tfplan
                '''

                sh 'docker compose run --rm terraform output'

                script {
                    env.API_BASE_URL = sh(
                        script: 'docker compose run --rm -T terraform output -raw url_docker',
                        returnStdout: true
                    ).trim()
                }
            }
        }

        stage('Docker Build') {
            steps {
                sh 'docker compose build frontend'
            }
        }

        stage('Despliegue Frontend') {
            steps {
                sh 'docker compose up -d frontend'
                sh 'docker compose ps'
            }
        }

        stage('Esperar API') {
            steps {
                sh '''
                    for intento in $(seq 1 12); do
                        if docker compose exec -T frontend python -c 'import urllib.request; print(urllib.request.urlopen("http://localhost:8080/api/health", timeout=25).read().decode())'; then
                            exit 0
                        fi

                        sleep 5
                    done

                    exit 1
                '''
            }
        }

        stage('Pruebas HTTP Smoke') {
            steps {
                sh '''
                    docker run --rm \
                        --network ea2-jenkins-net \
                        --user "$(id -u):$(id -g)" \
                        -v sise-jenkins-home:/workspace \
                        -w "$SHARED_WORKSPACE" \
                        python:3.12-slim \
                        python scripts/smoke.py --base-url http://frontend:8080/api
                '''
            }
        }

        stage('Archivar artefacto') {
            steps {
                archiveArtifacts(
                    artifacts: 'dist/lambda.zip',
                    fingerprint: true,
                    onlyIfSuccessful: true
                )
            }
        }
    }
}