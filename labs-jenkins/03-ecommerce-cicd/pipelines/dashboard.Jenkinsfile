
pipeline {
    agent {
        label 'frontend'
    }

    options {
        skipDefaultCheckout()

        disableConcurrentBuilds()

        buildDiscarder(logRotator(
            numToKeepStr: '20',
            artifactNumToKeepStr: '10'
        ))
    }

    parameters {
        choice(
            name: 'BUILD_MODE',
            choices: ['homelab', 'production'],
            description: 'Vite build mode'
        )
    }

    environment {
        IMAGE_REPOSITORY = 'duongbd1997/lacdau-dashboard'
    }

    stages {
        stage('Checkout') {
            steps {
                deleteDir()
                checkout scm
            }
        }

        stage('Install Dependencies') {
            steps {
                dir('shop/dash-board') {
                    sh 'npm ci'
                }
            }
        }

        stage('Generate Types') {
            steps {
                dir('shop/dash-board') {
                    sh 'npm run generate-types'
                }
            }
        }

        stage('Type Check') {
            steps {
                dir('shop/dash-board') {
                    sh 'npm run type-check'
                }
            }
        }

        stage('Unit Test') {
            steps {
                dir('shop/dash-board') {
                    sh 'npm run test:ci'
                }
            }

            post {
                always {
                    junit 'shop/dash-board/reports/unit-test.xml'
                }
            }
        }

        stage('Build Application') {
            steps {
                dir('shop/dash-board') {
                    sh '''
                        npm run build-only -- --mode "$BUILD_MODE"
                    '''
                }
            }
        }

        stage('Archive Artifacts') {
            steps {
                archiveArtifacts(
                    artifacts: 'shop/dash-board/dist/**',
                    fingerprint: true
                )
            }
        }

        stage('Build Docker Image') {
            steps {
                dir('shop/dash-board') {
                    script {
                        def shortCommit = sh(
                            script: 'git rev-parse --short=7 HEAD',
                            returnStdout: true
                        ).trim()

                        def mode = params.BUILD_MODE ?: 'homelab'

                        env.IMAGE_TAG = "${mode}-${env.BUILD_NUMBER}-${shortCommit}"
                        env.IMAGE_NAME = "${env.IMAGE_REPOSITORY}:${env.IMAGE_TAG}"
                    }

                    sh '''
                        echo "Building image: $IMAGE_NAME"

                        docker build -t "$IMAGE_NAME" .

                        docker image inspect "$IMAGE_NAME" \
                            --format 'Image ID: {{.Id}}'
                    '''
                }
            }
        }

        stage('Push Docker Image') {
            steps {
                withCredentials([
                    usernamePassword(
                        credentialsId: 'dockerhub-credentials',
                        usernameVariable: 'DOCKERHUB_USERNAME',
                        passwordVariable: 'DOCKERHUB_TOKEN'
                    )
                ]) {
                    sh '''
                        set +x

                        export DOCKER_CONFIG="$(mktemp -d)"
                        trap 'rm -rf "$DOCKER_CONFIG"' EXIT

                        printf '%s' "$DOCKERHUB_TOKEN" | docker login \
                            --username "$DOCKERHUB_USERNAME" \
                            --password-stdin

                        docker push "$IMAGE_NAME"
                    '''
                }
            }
        }

        stage('Deploy to Homelab') {
            when {
                expression {
                    params.BUILD_MODE == 'homelab'
                }
            }

            options {
                timeout(time: 5, unit: 'MINUTES')
            }

            steps {
                withCredentials([
                    sshUserPrivateKey(
                        credentialsId: 'homelab-deploy-ssh',
                        keyFileVariable: 'SSH_KEY',
                        usernameVariable: 'SSH_USER'
                    )
                ]) {
                    sh '''
                        echo "Deploying image: $IMAGE_NAME"

                        ssh -i "$SSH_KEY" \
                            -o IdentitiesOnly=yes \
                            -o BatchMode=yes \
                            -o StrictHostKeyChecking=yes \
                            -o ConnectTimeout=10 \
                            "$SSH_USER@host.docker.internal" \
                            "cd /home/duong/workspace/project-2024/shop && ./scripts/deploy-dashboard.sh '$IMAGE_TAG'"
                    '''
                }
            }
        }
    }
}
