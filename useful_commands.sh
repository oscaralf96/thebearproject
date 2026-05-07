aws cloudfront create-invalidation \
  --distribution-id E3O8PAU5HKJ7DN \
  --paths "/*" \
  --profile bearlab-dev


aws s3 sync . s3://oscar-dev-bearlab-frontend  --profile bearlab-dev

aws s3 cp index.html s3://oscar-dev-bearlab-frontend/index.html --profile bearlab-dev
aws s3 cp style.css s3://oscar-dev-bearlab-frontend/style.css --profile bearlab-dev
aws s3 cp script.js s3://oscar-dev-bearlab-frontend/script.js --profile bearlab-dev