# Use a lightweight Python base image
FROM python:3.13-slim

# Set the application directory
WORKDIR /app

# Prevent unnecessary Python cache files
ENV PYTHONDONTWRITEBYTECODE=1

# Display application logs immediately
ENV PYTHONUNBUFFERED=1

# Copy and install dependencies first
# This allows Docker to reuse cached layers
COPY requirements.txt .

RUN pip install --no-cache-dir -r requirements.txt

# Create a non-root user for security
RUN useradd --create-home appuser

# Copy the application files
COPY main.py database.py ./

# Run the application as a normal user
USER appuser

# Document the application port
EXPOSE 8000

# Start the Python API
CMD ["python", "-m", "uvicorn", "main:app", "--host", "0.0.0.0", "--port", "8000"]