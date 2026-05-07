# The Bear Project

A full-stack web application featuring a React frontend, a Django REST API backend, and AWS infrastructure fully managed as code using Terraform.

## Architecture & Tech Stack

- **Frontend**: React (Hosted as a static website on AWS S3 + CloudFront CDN).
- **Backend**: Django 4.1, Django REST Framework, SimpleJWT for authentication, PostgreSQL.
- **Infrastructure (IaC)**: Terraform, AWS (VPC, RDS, Compute, S3, CloudFront, Route 53, ACM, SES).

## Project Structure

- `backend/` - The Django REST API project.
  - `api/` - Main project settings and configurations.
  - `core_apps/users/` - Custom user model (`CustomUser`), JWT authentication, and website management.
  - `core_apps/landing/` - Landing page app.
- `iac/` - Terraform configuration files.
  - `modules/` - Reusable Terraform modules (`compute`, `database`, `delivery`, `networking`, `storage`).
  - `environments/dev/` - Configuration for the development environment.

## Setup & Local Development

### Backend (Django)

1. Navigate to the backend directory:
   ```bash
   cd backend
   ```
2. Create and activate a virtual environment:
   ```bash
   python -m venv venv
   source venv/bin/activate
   ```
3. Set up your environment variables. The application expects:
   - `ENVIRONMENT` (This dynamically sets the settings module, e.g., `base` or `dev`)
   - `DATABASE_URL` (e.g., `postgres://user:password@localhost:5432/dbname`)
4. Apply database migrations:
   ```bash
   python manage.py migrate
   ```
5. Start the development server:
   ```bash
   python manage.py runserver
   ```

### Infrastructure (Terraform)

1. Ensure your AWS CLI is configured with the necessary credentials.
2. Navigate to your target environment (e.g., `dev`): `cd iac/environments/dev`
3. Initialize Terraform: `terraform init`
4. Review the infrastructure plan: `terraform plan`
5. Provision the resources: `terraform apply`