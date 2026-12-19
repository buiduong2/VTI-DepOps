pipeline {
    agent { label 'frontend' }

    environment {
        IMAGE_NAME = 'duongbd1997/lacdau-dashboard:homelab-0-bad0000'
    }

    stages {
        stage('Verify Broken Image') {
            steps {
                sh 'docker image inspect "$IMAGE_NAME" --format "{{.Id}}"'
            }
        }

        stage('Push Broken Image') {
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

                        printf '%s' "$DOCKERHUB_TOKEN" | \
                            docker login \
                                --username "$DOCKERHUB_USERNAME" \
                                --password-stdin

                        docker push "$IMAGE_NAME"
                    '''
                }
            }
        }
    }
}