ACCOUNT_ID=$ACCOUNT_ID
REGION=us-east-1
REPO_NAME=dev-form-handler-repo
TAG=latest
FUNCTION_NAME=dev-form-handler

aws lambda update-function-code \
  --function-name $FUNCTION_NAME \
  --image-uri $ACCOUNT_ID.dkr.ecr.$REGION.amazonaws.com/$REPO_NAME:$TAG \
  --profile bearlab-dev