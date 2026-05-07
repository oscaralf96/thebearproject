#!/bin/bash

# 1. Subir Landing Principal
aws s3 cp landing/index.html s3://oscar-dev-bearlab-frontend/index.html --profile bearlab-dev

# 2. Sincronizar carpeta de Proyectos
aws s3 sync landing/projects/ s3://oscar-dev-bearlab-frontend/projects/ --profile bearlab-dev

# 3. Sincronizar Imágenes (si agregaste nuevas)
# aws s3 sync img/ s3://oscar-dev-bearlab-frontend/img/ --profile bearlab-dev

# 4. Invalidar CloudFront (Sustituye TU_ID_DISTRIBUCION)
# Esto es vital para que los botones "More info" funcionen de inmediato
aws cloudfront create-invalidation --distribution-id E3O8PAU5HKJ7DN --paths "/*" --profile bearlab-dev

echo "✅ Despliegue de The Bear Lab completado."