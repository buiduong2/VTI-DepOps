pipeline {
    agent none

    stages {
        stage('Verify Frontend Agent') {
            agent {
                label 'frontend'
            }

            steps {
                sh '''
                    echo "Node: $NODE_NAME"
                    echo "Workspace: $WORKSPACE"

                    hostname
                    whoami
                    pwd

                    node --version
                    npm --version
                    docker version
                '''
            }
        }

        stage('Verify Backend Agent') {
            agent {
                label 'java'
            }

            steps {
                sh '''
                    echo "Node: $NODE_NAME"
                    echo "Workspace: $WORKSPACE"

                    hostname
                    whoami
                    pwd

                    java -version
                    mvn --version
                    docker version
                '''
            }
        }
    }
}