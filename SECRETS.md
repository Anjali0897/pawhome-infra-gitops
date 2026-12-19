# Secrets
`secrets.yaml` holds demo values for a learning project. Base64 and plain text in git are not private.
For anything real: delete `secrets.yaml` from the repo and create it directly:
`kubectl create secret generic pawhome-secret --from-literal=DB_USER=root --from-literal=DB_PASSWORD=<pw> --from-literal=MYSQL_ROOT_PASSWORD=<pw> --from-literal=MYSQL_DATABASE=pawhome`
Better: AWS Secrets Manager with the External Secrets Operator.
