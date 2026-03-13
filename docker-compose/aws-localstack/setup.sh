echo "--- O que deseja sexecutar agora? ---"
echo "| 1 - Criar topico no SNS           |"
echo "| 2 - Criar fila no SQS             |"
echo "| 3 - Inscrever fila no topico SNS  |"
echo "| 0 - Sair do programa              |"
echo "-------------------------------------"

USER_INPUT=${USER_INPUT:0}

# 1. Criar o Tópico SNS
TOPIC_ARN=$(aws --endpoint-url=http://localhost:4566 sns create-topic --name meu-topico --query 'TopicArn' --output text)
echo "SNS Topic ARN: $TOPIC_ARN"

# 2. Criar a Fila SQS
QUEUE_URL=$(aws --endpoint-url=http://localhost:4566 sqs create-queue --queue-name minha-fila --query 'QueueUrl' --output text)
QUEUE_ARN=$(aws --endpoint-url=http://localhost:4566 sqs get-queue-attributes --queue-url $QUEUE_URL --attribute-names QueueArn --query 'Attributes.QueueArn' --output text)
echo "SQS Queue ARN: $QUEUE_ARN"

# 3. Inscrever a Fila no Tópico
aws --endpoint-url=http://localhost:4566 sns subscribe \
    --topic-arn $TOPIC_ARN \
    --protocol sqs \
    --notification-endpoint $QUEUE_ARN

echo "Setup finalizado! SNS agora envia para SQS."

#!/bin/bash

# Nome do bucket para o seu projeto Karz/GearSport
BUCKET_NAME="telemetria-bucket"

echo "Configurando S3 no LocalStack..."

# 1. Criar o Bucket
awslocal s3 mb s3://$BUCKET_NAME

# 2. Criar um arquivo de teste rápido (opcional)
echo "{\"vin\": \"TEST12345\", \"status\": \"online\"}" > /tmp/vehicle_init.json

# 3. Upload de arquivos para o bucket
# Se você tiver arquivos em uma pasta local, pode mapeá-la e dar um 'cp' aqui
awslocal s3 cp /tmp/vehicle_init.json s3://$BUCKET_NAME/initial-configs/config.json

echo "Bucket S3 '$BUCKET_NAME' criado e populado com sucesso!"