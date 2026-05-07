FROM public.ecr.aws/lambda/python:3.11

# Install the database driver
RUN pip install pg8000

# Copy function code
COPY handler.py ${LAMBDA_TASK_ROOT}

# Set the CMD to your handler
CMD [ "handler.lambda_handler" ]