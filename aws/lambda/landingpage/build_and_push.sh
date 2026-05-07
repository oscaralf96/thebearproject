#!/bin/bash
set -e

#CONFIGURATION
ACCOUNT_ID=$ACCOUNT_ID
REGION=us-east-1
REPO_NAME=dev-form-handler-repo
TAG=latest

# Use your actual profile name from 'aws configure list-profiles'
PROFILE="bearlab-dev"

aws ecr get-login-password --profile $PROFILE --region $REGION | docker login --username AWS --password-stdin $ACCOUNT_ID.dkr.ecr.$REGION.amazonaws.com

docker buildx build --platform linux/amd64 --provenance=false -t $REPO_NAME:$TAG .

docker tag $REPO_NAME:$TAG $ACCOUNT_ID.dkr.ecr.$REGION.amazonaws.com/$REPO_NAME:$TAG

docker push $ACCOUNT_ID.dkr.ecr.$REGION.amazonaws.com/$REPO_NAME:$TAG

echo "Image $REPO_NAME:$TAG has been built and pushed to ECR repository $REPO_NAME in account $ACCOUNT_ID, region $REGION."