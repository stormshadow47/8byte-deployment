pipeline {
    agent any
    
    environment {
        AWS_REGION = 'us-east-1'
        IMAGE_TAG = "${env.GIT_COMMIT.take(7)}"
        TERRAFORM_DIR = 'terraform/aws/environments'
        TRIVY_VERSION = '0.48.0'
    }
    
    parameters {
        choice(
            name: 'ENVIRONMENT',
            choices: ['staging', 'production'],
            description: 'Deployment environment'
        )
        booleanParam(
            name: 'SKIP_TESTS',
            defaultValue: false,
            description: 'Skip running tests'
        )
        booleanParam(
            name: 'SKIP_SECURITY_SCAN',
            defaultValue: false,
            description: 'Skip security scanning'
        )
    }
    
    stages {
        stage('Checkout') {
            steps {
                checkout scm
                script {
                    env.GIT_BRANCH = env.GIT_BRANCH ?: env.BRANCH_NAME
                }
            }
        }
        
        stage('Install Dependencies') {
            parallel {
                stage('Frontend Dependencies') {
                    steps {
                        sh '''
                            node --version
                            npm --version
                            npm install
                        '''
                    }
                }
                stage('Backend Dependencies') {
                    steps {
                        sh '''
                            python3 --version
                            cd api
                            python3 -m venv .venv
                            .venv/bin/python -m pip install -r requirements.txt
                            .venv/bin/python -m pip install pytest pytest-cov
                        '''
                    }
                }
            }
        }
        
        stage('Run Tests') {
            when {
                expression { !params.SKIP_TESTS }
            }
            parallel {
                stage('Frontend Tests') {
                    steps {
                        sh 'npm test'
                    }
                }
                stage('Backend Tests') {
                    steps {
                        sh '''
                            cd api
                            .venv/bin/pytest --cov=. --cov-report=xml --junitxml=junit.xml
                        '''
                    }
                    post {
                        always {
                            junit '**/junit.xml'
                            cobertura coberturaReportFile: '**/coverage.xml'
                        }
                    }
                }
            }
        }
        
        stage('Gitleaks Scan') {
            when {
                expression { !params.SKIP_SECURITY_SCAN }
            }
            steps {
                script {
                    try {
                        sh '''
                            wget https://github.com/gitleaks/gitleaks/releases/download/v8.18.0/gitleaks_8.18.0_linux_x64.tar.gz
                            tar -xzf gitleaks_8.18.0_linux_x64.tar.gz
                            ./gitleaks detect --source . --verbose --report-format json --report-file gitleaks-report.json
                        '''
                    } catch (Exception e) {
                        error("Gitleaks scan failed: ${e}")
                    }
                }
            }
            post {
                always {
                    archiveArtifacts artifacts: 'gitleaks-report.json', allowEmptyArchive: true
                }
            }
        }
        
        stage('Get Terraform Outputs') {
            steps {
                script {
                    def envDir = "${env.TERRAFORM_DIR}/${params.ENVIRONMENT}"
                    dir(envDir) {
                        withAWS(credentials: 'aws-credentials', region: "${env.AWS_REGION}") {
                            sh 'terraform init -upgrade -reconfigure'
                            def outputs = sh(script: 'terraform output -json', returnStdout: true).trim()
                            def jsonSlurper = new groovy.json.JsonSlurper()
                            def tfOutputs = jsonSlurper.parseText(outputs)

                            env.ECR_FRONTEND_URL = tfOutputs.ecr_frontend_repository_url.value
                            env.ECR_BACKEND_URL = tfOutputs.ecr_backend_repository_url.value
                            env.ALB_DNS_NAME = tfOutputs.alb_dns_name.value
                            env.BACKEND_SERVICE_NAME = tfOutputs.backend_ecs_service_name.value
                            env.FRONTEND_SERVICE_NAME = tfOutputs.frontend_ecs_service_name.value
                            env.BACKEND_CLUSTER_ID = tfOutputs.backend_ecs_cluster_id.value
                            env.FRONTEND_CLUSTER_ID = tfOutputs.frontend_ecs_cluster_id.value
                        }
                    }

                    echo "ECR Frontend URL: ${env.ECR_FRONTEND_URL}"
                    echo "ECR Backend URL: ${env.ECR_BACKEND_URL}"
                    echo "ALB DNS Name: ${env.ALB_DNS_NAME}"
                    echo "Backend Service: ${env.BACKEND_SERVICE_NAME}"
                    echo "Frontend Service: ${env.FRONTEND_SERVICE_NAME}"
                }
            }
        }
        
        stage('Build Docker Images') {
            steps {
                script {
                    docker.build("todoapp-frontend:${env.IMAGE_TAG}", ".")
                    docker.build("todoapp-backend:${env.IMAGE_TAG}", "./api")
                }
            }
        }
        
        stage('Trivy Security Scan') {
            when {
                expression { !params.SKIP_SECURITY_SCAN }
            }
            parallel {
                stage('Scan Frontend') {
                    steps {
                        sh '''
                            wget https://github.com/aquasecurity/trivy/releases/download/v0.48.0/trivy_0.48.0_Linux-64bit.tar.gz
                            tar -xzf trivy_0.48.0_Linux-64bit.tar.gz
                            ./trivy image --severity CRITICAL,HIGH --format table todoapp-frontend:${env.IMAGE_TAG}
                            ./trivy image --severity CRITICAL,HIGH --format sarif --output trivy-frontend-results.sarif todoapp-frontend:${env.IMAGE_TAG}
                        '''
                    }
                    post {
                        always {
                            archiveArtifacts artifacts: 'trivy-frontend-results.sarif', allowEmptyArchive: true
                        }
                    }
                }
                stage('Scan Backend') {
                    steps {
                        sh '''
                            wget https://github.com/aquasecurity/trivy/releases/download/v0.48.0/trivy_0.48.0_Linux-64bit.tar.gz
                            tar -xzf trivy_0.48.0_Linux-64bit.tar.gz
                            ./trivy image --severity CRITICAL,HIGH --format table todoapp-backend:${env.IMAGE_TAG}
                            ./trivy image --severity CRITICAL,HIGH --format sarif --output trivy-backend-results.sarif todoapp-backend:${env.IMAGE_TAG}
                        '''
                    }
                    post {
                        always {
                            archiveArtifacts artifacts: 'trivy-backend-results.sarif', allowEmptyArchive: true
                        }
                    }
                }
            }
        }
        
        stage('Push to ECR') {
            steps {
                withAWS(credentials: 'aws-credentials', region: "${env.AWS_REGION}") {
                    script {
                        def ecrUrl = sh(
                            script: 'aws ecr get-authorization-token --output text --query "authorizationData[].proxyEndpoint"',
                            returnStdout: true
                        ).trim().replace('https://', '')
                        
                        sh """
                            aws ecr get-login-password --region ${env.AWS_REGION} | docker login --username AWS --password-stdin ${ecrUrl}
                            docker tag todoapp-frontend:${env.IMAGE_TAG} ${env.ECR_FRONTEND_URL}:${env.IMAGE_TAG}
                            docker push ${env.ECR_FRONTEND_URL}:${env.IMAGE_TAG}
                            docker tag todoapp-backend:${env.IMAGE_TAG} ${env.ECR_BACKEND_URL}:${env.IMAGE_TAG}
                            docker push ${env.ECR_BACKEND_URL}:${env.IMAGE_TAG}
                        """
                    }
                }
            }
        }
        
        stage('Deploy to ECS') {
            steps {
                withAWS(credentials: 'aws-credentials', region: "${env.AWS_REGION}") {
                    script {
                        parallel(
                            "Deploy Backend": {
                                sh """
                                    aws ecs update-service --cluster ${env.BACKEND_CLUSTER_ID} --service ${env.BACKEND_SERVICE_NAME} --force-new-deployment
                                    aws ecs wait services-stable --cluster ${env.BACKEND_CLUSTER_ID} --services ${env.BACKEND_SERVICE_NAME}
                                """
                            },
                            "Deploy Frontend": {
                                sh """
                                    aws ecs update-service --cluster ${env.FRONTEND_CLUSTER_ID} --service ${env.FRONTEND_SERVICE_NAME} --force-new-deployment
                                    aws ecs wait services-stable --cluster ${env.FRONTEND_CLUSTER_ID} --services ${env.FRONTEND_SERVICE_NAME}
                                """
                            }
                        )
                    }
                }
            }
        }
        
        stage('Health Check') {
            steps {
                script {
                    def albUrl = "http://${env.ALB_DNS_NAME}"
                    
                    retry(5) {
                        sleep(time: 30, unit: 'SECONDS')
                        sh "curl -f ${albUrl}/health || exit 1"
                    }
                }
            }
        }
    }
    
    post {
        success {
            echo "Pipeline completed successfully!"
            emailext (
                subject: "Jenkins Pipeline Success - ${env.JOB_NAME} #${env.BUILD_NUMBER}",
                body: """
                    <p>Deployment to <b>${params.ENVIRONMENT}</b> completed successfully!</p>
                    <p>
                        <ul>
                            <li>Job: ${env.JOB_NAME}</li>
                            <li>Build: #${env.BUILD_NUMBER}</li>
                            <li>Branch: ${env.GIT_BRANCH}</li>
                            <li>Commit: ${env.GIT_COMMIT}</li>
                            <li>Image Tag: ${env.IMAGE_TAG}</li>
                        </ul>
                    </p>
                """,
                to: "${env.NOTIFICATION_EMAIL}",
                mimeType: 'text/html'
            )
        }
        failure {
            echo "Pipeline failed!"
            emailext (
                subject: "Jenkins Pipeline FAILED - ${env.JOB_NAME} #${env.BUILD_NUMBER}",
                body: """
                    <p>Deployment to <b>${params.ENVIRONMENT}</b> FAILED!</p>
                    <p>
                        <ul>
                            <li>Job: ${env.JOB_NAME}</li>
                            <li>Build: #${env.BUILD_NUMBER}</li>
                            <li>Branch: ${env.GIT_BRANCH}</li>
                            <li>Commit: ${env.GIT_COMMIT}</li>
                        </ul>
                    </p>
                    <p>Please check the Jenkins console output for details.</p>
                """,
                to: "${env.NOTIFICATION_EMAIL}",
                mimeType: 'text/html'
            )
        }
        always {
            sh '''
                docker rmi todoapp-frontend:${env.IMAGE_TAG} || true
                docker rmi todoapp-backend:${env.IMAGE_TAG} || true
                rm -f gitleaks_8.18.0_linux_x64.tar.gz gitleaks-report.json
                rm -f trivy_0.48.0_Linux-64bit.tar.gz trivy-*-results.sarif
            '''
        }
    }
}
