import json
import os
import pg8000.native
import boto3
from botocore.exceptions import ClientError

# Configuración fuera del handler (Global)
DB_HOST = os.environ.get('DB_HOST').split(':')[0]
DB_NAME = os.environ.get('DB_NAME', 'leads_db')
DB_USER = os.environ.get('DB_USER')
DB_PASS = os.environ.get('DB_PASS')



def lambda_handler(event, context):
    conn = None
    try:
        print("Iniciando procesamiento de evento...")
        body = json.loads(event['body'])
        name = body.get('name')
        email = body.get('email')
        message = body.get('message')
        
        # 1. Intento de Conexión a DB
        print(f"Conectando a host: {DB_HOST}")
        conn = pg8000.native.Connection(
            host=DB_HOST,
            database=DB_NAME,
            user=DB_USER,
            password=DB_PASS,
            timeout=10 # No dejes que la conexión a DB sola tome 30s
        )
        print("¡Conexión DB exitosa!")

        # Buscamos tablas creadas por el usuario (esquema 'public')
        query_tables = """
            SELECT table_name 
            FROM information_schema.tables 
            WHERE table_schema = 'public';
        """
        tables = conn.run(query_tables)
        
        if not tables:
            print("⚠️ ADVERTENCIA: No se encontraron tablas en el esquema 'public'. ¿Se ejecutó el script de inicialización?")
        else:
            print(f"📂 Tablas encontradas: {[row[0] for row in tables]}")

        # Ensure table exists (In a real app, do this via migrations)
        conn.run("CREATE TABLE IF NOT EXISTS leads (id SERIAL PRIMARY KEY, name TEXT, email TEXT, message TEXT, created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP)")
        
        conn.run("INSERT INTO leads (name, email, message) VALUES (:n, :e, :m)", n=name, e=email, m=message)
        conn.close()

        # Inicialización de SES
        ses_client = boto3.client('ses', region_name='us-east-1')
        print(f"Región de SES: {ses_client.meta.region_name}")

        # 3. Send Email via SES
        send_email(ses_client, name, email, message)

        return {
            "statusCode": 200,
            'headers': {
                'Access-Control-Allow-Origin': '*', # O tu dominio específico
                'Access-Control-Allow-Headers': 'Content-Type',
                'Access-Control-Allow-Methods': 'OPTIONS,POST'
            },
            "body": json.dumps({"status": "Success"})
        }

    except Exception as e:
        print(f"ERROR DETECTADO: {str(e)}")
        return {
            "statusCode": 500,
            "body": json.dumps({"error": str(e)})
        }
    finally:
        if conn is not None:
            try:
                conn.close()
                print("--- Conexión de base de datos cerrada correctamente ---")
            except pg8000.native.InterfaceError:
                # Si ya estaba cerrada, simplemente lo ignoramos
                print("--- La conexión ya estaba cerrada, ignorando InterfaceError ---")

def send_email(ses_client, name, email, message):
    SENDER = "admin@the-bear-lab.com" # Must be verified in SES
    RECIPIENT = "oscar.developer.502@gmail.com" # Your email
    
    try:
        ses_client.send_email(
            Source=SENDER,
            Destination={'ToAddresses': [RECIPIENT]},
            Message={
                'Subject': {'Data': f"New Lead from Portfolio: {name}"},
                'Body': {'Text': {'Data': f"Name: {name}\nEmail: {email}\nMessage: {message}"}}
            }
        )
    except ClientError as e:
        print(e.response['Error']['Message'])